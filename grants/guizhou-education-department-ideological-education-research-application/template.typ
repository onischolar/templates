#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
 let blind=meta.is_blind
 let a=if blind{()}else{meta.authors}
 let lead=a.at(0,default:(:))
 let members=a.slice(calc.min(1,a.len()))
 let n(x)={let z=x.at("name",default:"");if z==none{""}else{z}}
 let g(k)={let v=meta.at(k,default:"");if v==none{""}else{str(v)}}
 let p(k)=if blind{""}else{g(k)}
 let u(x)=x.at("affiliation_list",default:()).map(i=>i.name).join("；")
 let st=p("leader").replace("｜","|").split("|")
 let td=p("team").replace("；",";").split(";").map(x=>x.replace("｜","|").split("|"))
 let c(x,i)=x.at(i,default:"")
 let s(k)=slots.at(k,default:[])
 let topic=g("topic")
 let grade=g("category")
 let grade-name=("A":"重点课题","B":"一般课题","C":"青年课题").at(grade,default:"")
 let area=if p("unit")==""{u(lead)}else{p("unit")}
 let topics=("A.大中小学思政课一体化建设研究　 B.高校“马院+书院”协同育人工作研究",
 "C.思政工作队伍建设与能力提升研究　 D.高校辅导员工作研究",
 "E.大中小学心理健康教育工作研究　 F.高校马克思主义学院内涵式发展研究",
 "G.思政课教学改革与质量提升研究　 H.民办高校思想政治工作研究")
 show: oni-academic-defaults
  show std.heading: set text(size:12pt)
 set document(title:meta.title,author:a.map(n))
 set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(left:65.3pt,right:64.7pt,top:85pt,bottom:66pt))
 show footnote.entry:it=>pad(bottom:12pt,it)
 set par(leading:10pt,spacing:10pt)
 let safe(x,w)=context{
  let y=if x==none{""}else{str(x)}
  for m in y.matches(regex("[!-~]+|[^!-~]+")){
   let z=m.text
   if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w{text(z)}
   else{let b="";for c in z.clusters(){if b!="" and measure(text(b+c)).width>w{text(b);linebreak();b=c}else{b+=c}};text(b)}
  }
 }
 let hc(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
 let room(h,w,x)=context{let y=measure(block(width:w,x)).height;x;if y < h{v(h - y)}}
 let F(x)=block(width:100%,above:0pt,below:0pt,stroke:.5pt,inset:5.5pt,breakable:true,x)
 let H(x)=block(sticky:true,above:0pt,below:12pt,text(font:zh-sans,size:16pt,x))
 let seal=[年#h(9pt)月#h(9pt)日]
 let cover(q)={
  text(font:zh-sans,size:16pt)[附件 2]
  v(23pt*q)
  grid(columns:(72pt,65pt),table(columns:(1fr,),stroke:.5pt,inset:5pt,align:center,hc(18pt,text(size:10.5pt)[项目登记号])),rect(height:28pt,width:65pt,stroke:.5pt))
  v(55pt*q)
  align(center,text(font:zh-serif,size:26pt,weight:"bold")[省教育厅 2027 年度思想政治教育研究])
  v(14pt*q)
  align(center,text(font:zh-serif,size:26pt,weight:"bold")[课题申报书])
  v(72pt*q)
  set text(font:zh-fangsong,size:16pt)
  let L(t,x)=grid(columns:(111pt,1fr),align:horizon,text(weight:"bold",t),block(width:237pt,above:0pt,below:0pt,hc(20pt,safe(x,237pt))))
  pad(left:72.5pt,{
   L([课题类别],grade-name);v(24pt*q)
   L([课题名称],meta.title);v(24pt*q)
   L([选题类别],topic);v(24pt*q)
   L([申 报 人],n(lead));v(24pt*q)
   L([责任单位],area);v(24pt*q)
   L([填表日期],p("date"))
  })
  v(85pt*q)
  align(center,text(font:zh-kai,size:16pt)[贵州省教育厅])
  v(14pt*q)
  align(center,text(font:zh-kai,size:16pt)[2026 年 12 月])
 }
 context{
  let fit(l:0.0,r:1.0,n:8)={let m=(l+r)/2;if n==0{l}else if measure(block(width:465pt,cover(m))).height < 679pt{fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}}
  cover(fit())
 }
 pagebreak(weak:true)
 align(center,text(font:zh-sans,size:16pt)[申报人承诺])
 v(16pt)
 {
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:2em,all:true))
  [本人已认真阅读《省教育厅关于组织开展2027年度思想政治教育研究课题和“金课”“金微课”申报工作的通知》，对本《申报书》所填各项内容的真实性和有效性负责，保证没有知识产权争议。如获准立项，本人承诺：以本《申报书》为有法律约束力的协议，遵守相关管理规章制度，严格按计划认真开展研究工作，取得预期研究成果。贵州省教育厅有权使用本《申报书》的所有数据和资料。若本《申报书》填报失实或违反有关规定，本人愿承担全部责任。]
 }
 v(40pt)
 pad(left:266pt,text(font:zh-strong,size:14pt)[申报人（签字）])
 v(16pt)
 pad(left:299pt,text(font:zh-fangsong,size:14pt,seal))
 v(61pt)
 align(center,text(font:zh-sans,size:16pt)[填写说明])
 v(28pt)
 {
  set text(font:zh-kai)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
  for t in (
    "一、《申报书》请用计算机填写，所有表格均可加行加页，排版清晰。",
    "二、封面上方“项目登记号”，申报人不得填写；“课题类别”填写“重点课题”“一般课题”或“青年课题”；“课题名称”一般不加副标题。",
    "三、“选题类别”参照《选题指南》按所选项填1个字符。“（一）大中小学思政课一体化建设研究”填A，“（二）高校‘马院+书院’协同育人工作研究”填B，“（三）思政工作队伍建设与能力提升研究”填C，“（四）高校辅导员工作研究”填D，“（五）大中小学心理健康教育工作研究”填E，“（六）高校马克思主义学院内涵式发展研究”填F，“（七）思政课教学改革与质量提升研究”填G，“（八）民办高校思想政治工作研究”填H。",
    "四、《数据表》的填写和录入，相关问题可咨询厅思政部。",
    "五、《申报书》纸质版报送一式3份，统一用A3纸双面印制、中缝装订。各市（州）教育局统筹辖区内中小学及教研部门思政教研员统一报送，各高校、省属中学、省教科院及省教师发展中心直接向厅思政部报送。",
  ){ t;parbreak() }
 }
 pagebreak(weak:true)
 set page(footer:context{
  let i=counter(page).get().first()
  let t=text(font:zh-fangsong,size:14pt)[— #i —]
  if calc.rem(i,2)==0{align(left,t)}else{pad(left:321pt,t)}
 },footer-descent:2pt)
 counter(page).update(1)
 H[一、数据表]
 {
  set text(size:10.5pt)
  set par(leading:8.8pt,spacing:8.8pt)
  set block(spacing:0pt)
  let expr(t,v)=[（#v） #h(3pt)#t]
  table(columns:(58pt,1fr),stroke:.5pt,inset:4pt,align:(left+horizon,left+horizon),
   hc(28pt,[课题名称]),safe(meta.title,398pt),
   hc(28pt,[关键词]),safe(g("keywords"),398pt),
   hc(27.4pt,[课题类别]),expr([A.重点课题　 B.一般课题　 C.青年课题],grade),
   hc(23.8pt,[研究类型]),expr([A.基础研究　 B.应用研究　 C.综合研究　 D.其他研究],g("research")),
   hc(70.7pt,[选题类别]),stack(dir:ttb,spacing:6pt,expr(topics.first(),topic),..topics.slice(1).map(t=>pad(left:35pt,t))))
  table(columns:(63pt,85pt,38pt,45pt,38pt,44pt,59pt,1fr),stroke:.5pt,inset:4pt,align:center+horizon,
   hc(32.1pt,[负责人#linebreak()姓名]),safe(n(lead),81pt),[性别],safe(c(st,0),36pt),[民族],safe(c(st,1),35pt),[出生日期],if c(st,2)==""{seal}else{safe(c(st,2),84pt)},
   hc(23.9pt,[职称]),table.cell(colspan:3,safe(c(st,3),164pt)),table.cell(colspan:2,[研究专长]),table.cell(colspan:2,safe(c(st,4),137pt)),
   hc(27.9pt,[学历学位]),table.cell(colspan:3,safe(c(st,5),164pt)),table.cell(colspan:2,[身份证号]),table.cell(colspan:2,safe(c(st,6),137pt)),
   hc(30.1pt,[联系电话]),table.cell(colspan:3,safe(p("phone"),164pt)),table.cell(colspan:2,[电子邮箱]),table.cell(colspan:2,safe(p("email"),137pt)),
   hc(32.1pt,[工作单位及#linebreak()行政职务]),table.cell(colspan:7,safe(if c(st,7)==""{u(lead)}else{u(lead)+"；"+c(st,7)},396pt)))
  let count=if members.len()==0{4}else{members.len()}
  let ch="课题组成员".clusters()
  table(columns:(25pt,54pt,80pt,48pt,43pt,70pt,59pt,1fr),stroke:.5pt,inset:4pt,align:center+horizon,
   table.header([],..([姓名],[身份证号],[学历学位],[职称],[工作单位],[研究专长],[本人签字#linebreak()（签字即代表承诺保证以足够的时间和精力参与研究）]).map(t=>hc(60.4pt,t))),
   ..range(count).map(i=>{
    let b=members.at(i,default:(:));let t=td.at(i,default:())
    let lo=int(calc.floor(i * ch.len()/count));let hi=int(calc.floor((i+1) * ch.len()/count))
    let side=table.cell(stroke:(top:none,bottom:if i+1==count{.5pt}else{none},left:.5pt,right:.5pt),stack(dir:ttb,spacing:2pt,..ch.slice(lo,hi)))
    (side,..(hc(27.9pt,safe(n(b),45pt)),safe(c(t,0),71pt),safe(c(t,1),39pt),safe(c(t,2),34pt),safe(u(b),61pt),safe(c(t,3),50pt),[]).map(y=>table.cell(breakable:false,y)))
   }).flatten())
 }
 pagebreak(weak:true)
 H[二、课题设计论证]
 let note(t)={set par(leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true));for x in t{x;parbreak()}}
 F({
  note((text(weight:"bold")[本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰、层次分明、内容翔实、排版规范（总字数不超过7000字）。],
   [1. [选题说明] 选题所研究的具体问题、研究视角和核心概念（300字以内）。],
   [2. [选题依据] 研究动态（略写）；相对于已有研究特别是同类项目的独到学术价值和应用价值。],
   [3. [研究内容] 课题研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）],
   [4. [创新之处] 在学术观点、研究方法等方面的特色和创新。],
   [5. [预期成果] 成果形式、宣传转化及预期学术价值和社会效益等。（略写）],
   [6. [参考文献] 开展本课题研究的主要中外参考文献。（略写）]))
  room(350pt,454pt,s("body"))
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
 })
 pagebreak(weak:true)
 H[三、研究基础]
 F({
  note((text(weight:"bold")[本表参照以下提纲撰写，要求填写内容真实准确。],
   [1. [学术简历] 申报人主要学术简历，在相关研究领域的学术积累和贡献等。],
   [2. [前期成果] 申报人前期相关代表性研究成果及其与本研究的学术递进关系。],
   [3. [承担项目] 申请人承担的各级各类科研项目情况，包括项目名称、资助机构、资助金额、结项情况、研究起止时间等。],
   [4. [与已承担项目或博士论文的关系] 凡以各级各类项目或博士学位论文（博士后出站报告）为基础申报的课题，须阐明已承担项目或学位论文（报告）与本课题的联系和区别。（略写）]))
  room(342pt,454pt,if blind{[]}else{s("foundation")})
 })
 block(above:6pt,text(size:10.5pt)[说明：前期相关代表性研究成果限报5项，注明作者、成果名称、形式（如论文、专著、研究报告等）、发表刊物或出版社名称、发表或出版时间等信息。与本课题无关的成果不能作为前期成果填写；合作者注明作者排序。])
 pagebreak(weak:true)
 H[四、申报人所在单位审核意见]
 F({
  note(([申报书所填写的内容是否属实；申报人及课题组成员的政治和业务素质是否适合承担本课题的研究工作；是否存在师德失范行为；本单位能否提供完成本课题所需的时间和条件；本单位是否同意承担本项目的管理任务和信誉保证。（若申报人为市〈州〉所辖中小学的，市〈州〉教育局应审核后加盖公章。）],))
  v(90pt)
  pad(left:80pt,grid(columns:(221pt,1fr),[科研管理部门公章（只针对高校）],[单位公章]))
  v(12pt)
  pad(left:44pt,grid(columns:(222pt,1fr),seal,seal))
  v(59pt)
 })
 v(16pt)
 H[五、省教育厅审核意见]
 F({v(112pt);pad(left:151pt,[单位公章]);v(10pt);pad(left:320pt,seal);v(70pt)})
 context{let x=s("appendix");if measure(block(width:454pt,x)).height>0pt{pagebreak(weak:true);x}}
}
