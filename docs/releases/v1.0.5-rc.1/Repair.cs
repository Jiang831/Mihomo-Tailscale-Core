using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Security.Cryptography;
using System.Security.Principal;
using System.Windows.Forms;
using Microsoft.Win32;
[assembly: AssemblyFileVersion("1.0.5.1")]
[assembly: AssemblyInformationalVersion("1.0.5-rc.1")]
[assembly: AssemblyProduct("ClashVerge-T")]
class Repair {
 const string New="__HASH__", Old="6B74C6996DFC4D559B0CCC67E95EC679E7D7E4215BDBB06AC83ED6D10C07DA96", Third="7817CB38C8219C89EE9B6A536F387B7B7C967552A9517EC92F2A1110411ABB72";
 const string Core="3D8F0EE3EB5A968B9BBBB502A430AB2C247695FC14D0C0BA140DC4433DC575A1", Title="ClashVerge-T  v1.0.5-rc.1";
 const string Reg=@"SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\";
 static string app,core,launcher,restore,b;
 static string[] files;
 static void Paths(string pf,string menu,string desk){
  app=pf+@"\Clash Verge\clash-verge.exe"; core=Path.GetDirectoryName(app)+@"\verge-mihomo.exe";
  launcher=pf+@"\JZH-MT for Clash Verge\JZH-Launcher.exe";restore=Path.GetDirectoryName(launcher)+@"\Restore-Upstream.exe";
  b=pf+@"\Clash Verge\.repair-105-rc1";
  files=new[]{app,menu+@"\ClashVerge-T.lnk",menu+@"\Clash Verge.lnk",menu+@"\ClashVerge-T\ClashVerge-T.lnk",menu+@"\ClashVerge-T\ClashVerge-T 维护.lnk",menu+@"\ClashVerge-T\卸载 ClashVerge-T.lnk",desk+@"\ClashVerge-T.lnk",desk+@"\Clash Verge.lnk"};
 }
 static void Check(bool ok,string msg){if(!ok)throw new Exception(msg);}
 static void Safe(string p){
  for(;p!=null;p=Path.GetDirectoryName(p)){
   try{Check((File.GetAttributes(p)&FileAttributes.ReparsePoint)==0,"目录或文件重定向，停止操作 "+p);}
   catch(FileNotFoundException){}catch(DirectoryNotFoundException){}
  }
 }
 static string Hash(string p){if(!File.Exists(p))return "-";using(var s=File.OpenRead(p))return Digest(s);}
 static string Digest(Stream s){using(var h=SHA256.Create())return BitConverter.ToString(h.ComputeHash(s)).Replace("-","");}
 static Stream Payload(){return new GZipStream(Assembly.GetExecutingAssembly().GetManifestResourceStream("client.gz"),CompressionMode.Decompress);}
 static bool Known(string h){return h==Old||h==Third;}
 static bool Eq(string a,string b1){return String.Equals(a,b1,StringComparison.OrdinalIgnoreCase);}
 static dynamic Link(string p){dynamic w=Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));return w.CreateShortcut(p);}
 static void Make(string p,string target,string args){
  dynamic l=Link(p);l.TargetPath=target;l.WorkingDirectory=Path.GetDirectoryName(target);l.Arguments=args;l.IconLocation=target+",0";l.Save();
 }
 static void Validate(int i,bool legacy){
  string p=files[i];if(!File.Exists(p))return;
  dynamic l=Link(p);string t=l.TargetPath,a=l.Arguments;
  bool ok=i==5?legacy&&Eq(t,restore)&&a=="":i==4?legacy&&Eq(t,launcher)&&a=="--maintenance":
    (Eq(t,app)&&a=="")||(legacy&&Eq(t,launcher)&&(a==""||(i==3&&a=="--from-folder")));
  Check(ok,"发现其他快捷方式，已停止 "+p);
 }
#if TEST
 static int hidden=-1;
 static bool fault;
 static int Registration(int? value){if(value.HasValue)hidden=value.Value;return hidden;}
#else
 static int Registration(int? value){
  using(var k=Registry.LocalMachine.OpenSubKey(Reg+"JZH-MT for Clash Verge",value.HasValue)){
   if(k==null)return -2;
   Check((string)k.GetValue("DisplayVersion")=="2.5.10.19","旧管理组件版本不匹配");
   if(value.HasValue){
    if(value.Value==-1)k.DeleteValue("SystemComponent",false);
    else k.SetValue("SystemComponent",value.Value,RegistryValueKind.DWord);
   }
   int v=(int)k.GetValue("SystemComponent",-1);Check(v>=-1&&v<=1,"登记异常");return v;
  }
 }
#endif
 static string Backup(int i){return b+"\\"+i+".bak";}
 static string[] Fingerprints(){return Array.ConvertAll(files,Hash);}
 static void Same(string[] h){Check(String.Join(",",h)==String.Join(",",Fingerprints()),"文件已变化，请保留现场");}
 static void Undo(bool manual){
  string[] before=File.ReadAllLines(b+@"\before");
  Check(before.Length==files.Length&&Known(before[0]),"备份异常");
  for(int i=0;i<files.Length;i++){Safe(Backup(i));Check(Hash(Backup(i))==before[i],"备份不匹配");}
  if(manual&&File.Exists(b+@"\done"))Same(File.ReadAllLines(b+@"\done"));
  if(manual&&!File.Exists(b+@"\done")){
   Check(Hash(app)==New||Hash(app)==before[0],"客户端已变化");
   for(int i=1;i<files.Length;i++)if(File.Exists(files[i])&&Hash(files[i])!=before[i])
    Check((i==1||i==6)&&Hash(files[i])==Hash(b+@"\direct.lnk"),"入口已变化");
  }
  int prev=Int32.Parse(File.ReadAllText(b+@"\reg"));
  for(int i=0;i<files.Length;i++){
   if(Hash(files[i])==before[i])continue;
   if(before[i]=="-")File.Delete(files[i]);
   else {Directory.CreateDirectory(Path.GetDirectoryName(files[i]));File.Copy(Backup(i),files[i],true);}
  }
  Same(before);
  if(prev!=-2)Check(Registration(prev)==prev,"登记还原失败");
  Directory.Move(b,b+"-restored-"+Guid.NewGuid().ToString("N"));
 }
 static void Apply(bool rollback){
  foreach(string p in files)Safe(p);Safe(core);Safe(b);Safe(launcher);Safe(restore);
  Check(Hash(core)==Core,"内核不匹配，请勿卸载");
#if !TEST
  Check(Process.GetProcessesByName("clash-verge").Length==0,"请从托盘退出所有 Clash Verge 客户端后重试");
  using(var k=Registry.LocalMachine.OpenSubKey(Reg+"Clash Verge"))
   Check(k!=null&&(string)k.GetValue("DisplayVersion")=="2.6.0","未找到匹配的 2.6.0 安装登记");
  using(var k=Registry.LocalMachine.OpenSubKey(@"SYSTEM\CurrentControlSet\Services\clash_verge_service"))Check(k!=null,"服务未登记");
#endif
  if(rollback){Undo(true);return;}
  if(File.Exists(b+@"\done")){Same(File.ReadAllLines(b+@"\done"));Check(Hash(app)==New,"版本异常");return;}
  Check(!Directory.Exists(b),"存在未完成的备份，请先还原");
  var before=Fingerprints();Check(Known(before[0]),"仅适用于默认目录中已核验的编译版 v1.0.3/4");
  int prev=Registration(null);
  bool legacy=Hash(launcher)=="F15DB53677B972093918C1BA044A297576890EF43339B8036D05CA7C49FB1E5C";
  string rh=Hash(restore);
  Check((prev==-2&&!File.Exists(launcher)&&!File.Exists(restore))||(legacy&&prev!=-2&&(rh=="794FEC7AD138268E2EA0C0960AC17E0EF9AA13B8DE74F338D2B5825503869752"||rh=="011CDD834B4C8F7F325D3F6EF13C78D7BFE05EDF6E7503FE835996FDC1BC2793")),"旧管理组件不匹配");
  for(int i=1;i<files.Length;i++)Validate(i,legacy);
  Directory.CreateDirectory(b);
  string stage=b+@"\client.new",link=b+@"\direct.lnk";
  try{
   using(var input=Payload())using(var output=File.Create(stage))input.CopyTo(output);
   Check(Hash(stage)==New,"安装包损坏");
   Make(link,app,"");
   for(int i=0;i<files.Length;i++)if(before[i]!="-"){
    File.Copy(files[i],Backup(i));Check(Hash(Backup(i))==before[i],"备份失败");
   }
   File.WriteAllText(b+@"\reg",prev.ToString());Same(before);
   File.WriteAllLines(b+@"\before",before);
  }catch{Directory.Move(b,b+"-unused-"+Guid.NewGuid().ToString("N"));throw;}
  try{
   File.Replace(stage,app,null);
   Check(Hash(app)==New,"客户端验证失败");
   bool desktop=before[6]!="-"||before[7]!="-";
   File.Copy(link,files[1],true);Validate(1,false);
   if(desktop){File.Copy(link,files[6],true);Validate(6,false);}
   for(int i=2;i<files.Length;i++)if(i!=6&&before[i]!="-")File.Delete(files[i]);
   if(prev!=-2)Check(Registration(1)==1,"旧登记归档失败");
#if TEST
   if(fault)throw new Exception("injected");
#endif
   Check(Hash(core)==Core,"内核发生变化");
   File.WriteAllLines(b+@"\after",Fingerprints());File.Move(b+@"\after",b+@"\done");
  }catch{Undo(false);throw;}
 }
#if TEST
 [STAThread] static int Main(string[] a){
  try {Test(a);return 0;} catch(Exception e){Console.Error.WriteLine(e);return 1;}
 }
 static void Test(string[] a){
  string root=Path.GetFullPath(a[0]);
  Check(!Directory.Exists(root),"fixture exists");Directory.CreateDirectory(root);Directory.CreateDirectory(root+@"\menu\ClashVerge-T");Directory.CreateDirectory(root+@"\desk");
  Paths(root,root+@"\menu",root+@"\desk");
  Directory.CreateDirectory(Path.GetDirectoryName(app));Directory.CreateDirectory(Path.GetDirectoryName(launcher));
  File.Copy(@"worktrees\extract-stable-104\clash-verge.exe",app);
  File.Copy(@"worktrees\extract-stable-104\verge-mihomo.exe",core);
  foreach(string p in new[]{launcher,restore})File.Copy(@".jzh-tmp\upgrade-check-1217\JZH-MT for Clash Verge\"+Path.GetFileName(p),p);
  Make(files[1],launcher,"");Make(files[2],app,"");Make(files[3],launcher,"--from-folder");Make(files[4],launcher,"--maintenance");Make(files[5],restore,"");
  string[] baseline=Fingerprints();
  Apply(false);Apply(false);Check(Hash(app)==New&&hidden==1&&Eq((string)Link(files[1]).TargetPath,app),"install");
  for(int i=2;i<files.Length;i++)Check(!File.Exists(files[i]),"duplicate");
  Apply(true);Same(baseline);Check(hidden==-1,"registry");
  Console.WriteLine("PASS mixed 104, repeat, links, desktop absent, rollback");
  fault=true;try{Apply(false);throw new Exception("fault missed");}catch(Exception e){if(e.Message!="injected")throw;}
  Same(baseline);Check(hidden==-1,"rollback");fault=false;
  Console.WriteLine("PASS late failure rollback");
  Make(files[6],core,"");var foreign=Fingerprints();
  try{Apply(false);throw new Exception("foreign accepted");}catch(Exception e){if(!e.Message.Contains("其他快捷"))throw;}Same(foreign);
  Console.WriteLine("PASS reject unrelated link");
  File.Copy(@"worktrees\extract-stable-103\clash-verge.exe",app,true);
  Make(files[6],launcher,"");Make(files[7],app,"");baseline=Fingerprints();Apply(false);
  Check(Eq((string)Link(files[6]).TargetPath,app)&&!File.Exists(files[7]),"desktop");Apply(true);Same(baseline);
  Console.WriteLine("PASS 103 desktop merge, rollback");
  for(int j=1;j<files.Length;j++)if(j!=2)File.Delete(files[j]);
  File.Delete(launcher);File.Delete(restore);hidden=-2;
  baseline=Fingerprints();Apply(false);File.Delete(b+@"\done");Apply(true);Same(baseline);
  Console.WriteLine("PASS direct 103, interrupted recovery");
  File.AppendAllText(app,"changed");baseline=Fingerprints();
  try{Apply(false);throw new Exception("changed accepted");}catch(Exception e){if(!e.Message.Contains("仅适用"))throw;}Same(baseline);
  Console.WriteLine("PASS reject unknown client");
 }
#else
 [STAThread] static int Main(string[] args){
  try{
   if(args.Length==1&&args[0]=="--verify"){using(var s=Payload())return Digest(s)==New?0:2;}
   Paths(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),Environment.GetFolderPath(Environment.SpecialFolder.CommonPrograms),Environment.GetFolderPath(Environment.SpecialFolder.CommonDesktopDirectory));
   bool admin=new WindowsPrincipal(WindowsIdentity.GetCurrent()).IsInRole(WindowsBuiltInRole.Administrator);
   if(admin&&args.Length==1&&(args[0]=="--apply"||args[0]=="--undo")){Apply(args[0]=="--undo");return 0;}
   Check(!admin&&args.Length==0,"请使用日常登录账户直接双击，不要选择以管理员身份运行。");
   bool undo=File.Exists(b+@"\before");
   DialogResult answer=MessageBox.Show(undo?
    "还原备份的客户端、公共快捷方式和旧组件显示状态？\n请先退出客户端。还原不会撤销个人设置或自启选择。":
    "请先从系统托盘退出 Clash Verge，无需卸载。\n将备份并更新客户端，合并公共快捷方式，保留核心、服务和数据目录。\n\n是否同时为当前用户启用登录自启？\n是  ·  安装并启用自启\n否  ·  安装并沿用现有设置\n取消  ·  不安装",Title,undo?MessageBoxButtons.OKCancel:MessageBoxButtons.YesNoCancel,MessageBoxIcon.Question,undo?MessageBoxDefaultButton.Button2:MessageBoxDefaultButton.Button1);
   if(answer==DialogResult.Cancel)return 0;
   using(var child=Process.Start(new ProcessStartInfo(Application.ExecutablePath,undo?"--undo":"--apply"){Verb="runas",UseShellExecute=true})){
    child.WaitForExit();if(child.ExitCode!=0)return 1;
   }
   if(undo){MessageBox.Show("已还原客户端、公共快捷方式和旧组件显示状态。",Title);return 0;}
   Check(Hash(app)==New,"安装后校验失败");
   var start=new ProcessStartInfo(app){UseShellExecute=false,WorkingDirectory=Path.GetDirectoryName(app)};
   start.EnvironmentVariables.Remove("CLASHVERGE_T_REPAIR_LOGON");
   if(answer==DialogResult.Yes)start.EnvironmentVariables["CLASHVERGE_T_REPAIR_LOGON"]="enable";
   Process.Start(start);
   MessageBox.Show("文件和公共入口已更新。请检查自启开关、订阅和节点，重启登录后再确认自启。再次运行本包可还原程序和入口。",Title);return 0;
  }catch(Exception e){MessageBox.Show(e.Message,Title,MessageBoxButtons.OK,MessageBoxIcon.Error);return 1;}
 }
#endif
}

