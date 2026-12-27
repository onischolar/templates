#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let named=not meta.is_blind
  let sg=latin-serif+zh-serif
  let he=zh-strong
  let v0(k)=meta.at(k,default:none)
  let value(k)=if v0(k)==none {""}else {v0(k)}
  let pv(k)=if named {value(k)}else {""}
  let s(k)=slots.at(k,default:none)
  let ps(k)=if named {s(k)}else {none}
  let has(x)=x not in (none,"",[],[ ])
  let people=if named {meta.authors.map(x=>x.name)}else {()}
  let name=if named {if has(pv("lead")) {pv("lead")}else {people.at(0,default:"")}}else {""}
  let br()=pagebreak(weak:true)
  let tx(a,x,font:sg,bold:false)=text(font:font,size:a,top-edge:a,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let ct(a,x,font:sg,bold:false)=align(center,tx(a,x,font:font,bold:bold))
  let dim=(x:90pt,y:72pt)
  let open-mark=<fjes-main>
  let cover-folio=context {
    if query(open-mark).len()==0 or here().page() < query(open-mark).first().location().page() {
      align(if calc.odd(here().page()) {right}else {left},tx(10.5pt,str(here().page())))
    }
  }
  set document(title:meta.title,author:people)
  set page(paper:"a4",margin:dim,header:none,footer:cover-folio)
  set text(font:sg,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let fieldtext(x)=tx(12pt,x)
  let cell(x,n:1,min:24pt,a:center)=table.cell(colspan:n,align:a+horizon,
    grid(columns:(1fr,0pt),align:(a+horizon,left+horizon),fieldtext(x),box(width:0pt,height:calc.max(1pt,min - 7pt))))
  let cover-c(x,b:false)=block(width:100%,above:0pt,below:0pt,inset:(x:5pt,y:4pt),
    stroke:if b {(bottom:.5pt)}else {none},
    grid(columns:(1fr,0pt),align:(center+horizon,left+horizon),tx(16pt,x),box(width:0pt,height:34pt)))
  let outlinebox(w,x,ht)=pad(x:(415.3pt - w)/2,block(width:w,breakable:true,above:0pt,below:0pt,stroke:.55pt,inset:(x:6pt,y:6pt),{
    if has(x) {
      align(left,x)
      context {
        let xx=measure(block(width:w - 12pt,above:0pt,below:0pt,x)).height
        if xx < ht {v(ht - xx)}
      }
    }else {v(ht)}
  }))
  context {
  let extra=calc.max(0pt,measure(block(width:185pt,tx(16pt,meta.title))).height - 19pt)
  v(calc.max(23pt,67pt - extra*.25));ct(22pt,[福建省教育系统哲学社会科学研究项目],font:sg,bold:true);v(25pt);ct(22pt,[结项报告书],font:sg,bold:true)
  context {
    let x=measure(block(width:172pt,tx(16pt,meta.title))).height
    let e=calc.max(0pt,x - 19pt)
    v(calc.max(14pt,100pt - .80*e))
    align(center,block(width:377.25pt,grid(columns:(126.3pt,250.95pt),align:center+horizon,
      ..(([项 目 编 号],pv("project_no")),([学 科 分 类],value("discipline")),([项 目 类 别],value("project_type")),([项 目 名 称],meta.title),
        ([负责 人 姓名],name),([负责人所在单位#linebreak()（盖章）],pv("institution")),([填 表 日 期],pv("date"))).map(t=>(cover-c(t.first()),cover-c(t.last(),b:true))).flatten())))
    v(calc.max(14pt,52pt - .53*e));ct(16pt,[福 建 省 教 育 厅 制],font:he)
    v(7pt);ct(16pt,[2024 年 6 月修订])
  }
  }
  br()
  let choose(k)={
    let a=pv(k)
    let square(on)=box(width:10pt,height:10pt,baseline:15%,stroke:.55pt,align(center+horizon,if on {text(9pt,[√])}))
    [是#square(a=="是")　否#square(a=="否")]
  }
  v(33pt);ct(22pt,[声　　　明],font:he,bold:true);v(8pt)
  {
    set text(font:zh-fangsong+latin-serif,size:15pt,top-edge:15pt)
    set par(first-line-indent:(amount:30pt,all:true),leading:10pt,spacing:10pt,justify:true)
    par([本申请结项的研究成果不存在知识产权争议；福建省教育厅享有宣传介绍、推广应用本成果的权力。特此声明。])
    par([成果是否涉及敏感问题或其他不宜公开的内容：#choose("sensitive")])
    par([成果是否涉密：#choose("confidential")])
  }
  align(right,tx(15pt,[项目负责人（签章）#linebreak()年　月　日],font:zh-fangsong));v(64pt)
  ct(18pt,[填　表　说　明],font:he,bold:true);v(12pt)
  {
    set par(first-line-indent:(amount:24pt,all:true),leading:18pt,spacing:18pt,justify:true)
    par([一、本表适用于2023年立项的福建省教育系统哲学社会科学研究项目，如省中青年教师教育科研项目（社科类）一般项目等。])
    par([二、按照有关规定认真如实地填写表内栏目。无内容填写的栏目填写“无”；所填栏目不够用时可加附页；凡选择性栏目在选项上打“√”。])
    par([三、报送 A4 纸双面打印的《结项报告书》一式 1 份，另附最终成果复印件（包括期刊封面、目录及内容）或采用证明的成果材料一式 1 份。纸质版经项目负责人所在单位科研管理部门审核盖章，并在封面加盖学校公章后，上传系统。])
    par([四、福建省教育厅思政处通讯地址：福州市鼓楼区鼓屏路 162 号，电话：0591-87091525，邮政编码：350001。])
  }
  br()
  [#metadata(none)#open-mark]
  let head(x)=block(width:100%,above:0pt,below:5pt,sticky:true,tx(16pt,x,font:he,bold:true))
  let centered(x)=head(align(center,x))
  let col=(659,1242,1432,177,562,157,224,217,514,87,421,394,18,561,454,871,197,1232).map(i=>i*1fr)
  let data(w,content)=pad(x:(415.3pt - w)/2,block(width:w,above:0pt,below:0pt,content))
  let l0(pairs)=pairs.map(t=>cell(t.first(),n:t.last(),min:26pt)).flatten()
  let mark(c,x)=if value("route")==c {[#x　√]}else {x}
  let opts=grid(columns:(1fr,1fr,1fr,1.6fr),align:center,mark("A",[A．正常]),mark("B",[B．提前]),mark("C",[C．延期]),mark("D",[D．申请中止或撤销]))
  let leadcol=table.cell(rowspan:5,align:center+horizon,stack(dir:ttb,spacing:4pt,..([项],[目],[负],[责],[人])))
  let membercol=([姓　名],[单　位],[职称],[承担任务],[联系电话]).zip((1,5,6,3,2))
  let parse=pv("members").split("\n").filter(t=>t!="").map(q=>range(5).map(i=>q.split("｜").at(i,default:"")))
  let mem=if parse.len()>0 {parse}else {people.filter(p=>p!=name).map(p=>(p,"","","",""))}
  let n=calc.min(7,calc.max(6,mem.len()))
  let datum(i,blank-min:26pt)=mem.at(i,default:("","","","","")).zip((1,5,6,3,2)).map(t=>cell(t.first(),n:t.last(),min:if i>=mem.len(){blank-min}else{26pt}))
  v(8pt);head([一、数据表])
  let kw=if has(value("keywords_text")) {value("keywords_text")}else {value("keywords")}
  let data-record(blank-min:26pt)=table(columns:col,inset:(x:2pt,y:3.5pt),stroke:.5pt,align:center+horizon,
    ..l0((([结项成果名称],2),(value("result_title"),16),([主　题　词],2),(kw,16),
      ([预期成果形式],2),(value("expected_type"),6),([最终成果形式],6),(value("result_type"),4),
      ([计划完成时间],2),(value("planned"),3),([实际完成时间],6),(value("completed"),7),
      ([变　更　情况],2),(value("changes"),16),
      ([成果字数],2),([#value("words_k") 千字],1),([报送成果套数],7),(value("copies"),4),([是否计划出版],3),(value("planned_publication"),1),
      ([出版时间、单位],2),(value("publication"),16),([结　项　种类],2),(opts,16),([项目负责人及课题组主要成员简况],18))),
    leadcol,..l0((([姓　名],1),(name,2),([性别],2),(pv("sex"),3),([民族],3),(pv("nationality"),3),([出生日期],1),(pv("dob"),2),
      ([所在单位],1),(pv("institution"),7),([行政职务],3),(pv("administrative"),3),([专业职称],1),(pv("academic"),2),
      ([研究专长],1),(pv("expertise"),7),([学历],3),(pv("education"),3),([学位],1),(pv("degree"),2),
      ([通讯地址],1),(pv("address"),13),([邮政编码],1),(pv("postal"),2),
      ([联系电话],1),(pv("phone"),7),([E-mail],4),(pv("email"),5))),
    table.cell(rowspan:n+1,align:center+horizon,stack(dir:ttb,spacing:3pt,..([课],[题],[组],[主],[要],[成],[员]))),
    ..l0(membercol),..range(n).map(i=>datum(i,blank-min:blank-min)).flatten())
  context{
    let h=measure(block(width:472pt,data-record())).height
    let blank=calc.max(0,n - mem.len())
    let extra=calc.max(0pt,h - 664pt)
    let min=if blank>0{calc.max(18pt,26pt - extra/blank)}else{26pt}
    data(472pt,data-record(blank-min:min))
  }
  if mem.len()>n {
    data(472pt,table(columns:col,inset:(x:2pt,y:3.5pt),stroke:.5pt,align:center+horizon,
      table.header([成员],..l0(membercol),repeat:true),
      ..range(n,mem.len()).map(i=>([],..datum(i))).flatten()))
  }
  br()
  v(14pt);head([二、项目完成的总体情况])
  let bib=slots.bib_entries
  let bodytext=[
    #text(12pt,[主要内容提示：1.项目研究计划的执行情况；2.所取得的成绩和存在的问题等。（注：本栏可加页）。])
    #v(6pt)
    #s("body")
    #if slots.at("bibliography",default:none) not in (none,[],[ ]) {v(8pt);(slots.at("bib_manual", default: none));if bib.len()>0{oni-bib-default(mode:"hanging",entries:bib)}}
  ]
  outlinebox(468pt,bodytext,612pt)
  br()
  v(18pt);pad(left:16pt,head([三、成果摘要报告]))
  pad(left:42pt,[成果名称：#value("result_title")]);v(13pt)
  outlinebox(459pt,[
    #text(12pt,[主要内容与要求提示：1.研究成果的框架和基本内容；2.研究内容的前沿性和创新性；3.研究方法；4.学术价值、应用价值或社会影响等。（限2000字）])
    #v(10pt)
    #if has(s("abstract")) {s("abstract")}
    #v(332pt)
    #align(right,[项目负责人签字：#linebreak()年　月　日])
  ],249pt)
  br()
  v(16pt);head([四、经费决算表])
  let expense=(( [1.业务费],"business"),([2.劳务费],"labor"),([3.设备费],"equipment"),([4.其　他],"other"),([二、间接经费],"indirect"))
  data(455.6pt,table(columns:(.9fr,1.1fr,.9fr,1.1fr),stroke:.55pt,inset:(x:5pt,y:4pt),align:center+horizon,
    cell([经费来源]),cell(pv("grant_source")),cell([批准经费总额]),cell(pv("approved")),
    table.cell(colspan:4,align:left,[
      项目支出类别：
      #par([一、直接经费])
      #for t in expense {grid(columns:(105pt,1fr),align:left,t.first(),pv(t.last()));v(5pt)}
      #v(43pt)
    ]),
    table.cell(colspan:4,align:left+top,[项目经费支出需要特别说明的问题：#v(8pt)#if has(ps("fund-notes")) {ps("fund-notes")}else {v(76pt)}]),
    table.cell(colspan:4,align:left+top,[
      单位财务部门意见：#v(9pt)
      #if has(ps("finance-opinion")) {ps("finance-opinion")}else {v(92pt)}
      #grid(columns:(1fr,1fr),align:center,[财务部门负责人（签章）],[财务部门公章])
      #v(20pt)#align(right,[年　月　日])
    ])))
  br()
  v(14pt);head([五、审核意见])
  let verdict(h,k,how,min)=outlinebox(455.6pt,[
    #text(12pt,weight:"bold",h)#linebreak()
    #if has(ps(k)) {ps(k)}
    #v(min)
    #align(right,how)
  ],0pt)
  verdict([项目负责人所在部门意见],"department-opinion",[公　章　　　　　　负责人（签章）#linebreak()年　月　日],133pt)
  verdict([所在单位科研管理部门审核意见],"research-opinion",[公　章　　　　　　负责人（签章）#linebreak()年　月　日],111pt)
  verdict([教育厅意见],"education-opinion",[盖　章#linebreak()年　月　日],109pt)
}
