#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let exists(x)=x!=none and x!="" and x!=[]
  let blind=meta.is_blind==true
  let people=if blind {()} else {meta.authors}
  let year=field("year")
  let title=meta.title
  let practice=[#underline(emph(year)) 年暑期社会实践]
  let themes=("共话新征程，走深学笃行之路","聚焦高质量，走乡村振兴之路","青春献基层，走服务社会之路","科创向未来，走创新创业之路","访企拓岗位，走校企协同之路")
  let no=("1","2","3","4","5").position(i=>i==field("theme"))
  let theme=if no!=none {[主题#numbering("一",no+1)：#themes.at(no)]} else {[]}
  let latin=latin-serif.slice(0,2)
  let song=latin+zh-serif
  let hei=latin+zh-sans
  let mark(size,z,bold:false)=text(font:hei,size:size,weight:if bold {"bold"} else {"regular"},z)
  let subtitle=field("subtitle")
  let margins=(left:25mm,right:20mm,top:25mm,bottom:20mm)
  set document(title:title,author:people.map(a=>a.name))
  set text(font:song,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:10.5pt,spacing:10.5pt,justify:true,first-line-indent:(amount:2em,all:true))
  set page(paper:"a4",margin:margins,header:none,footer:none,numbering:none)

  if not blind {
    let raw=field("member-ids")
    let ids=if exists(raw){str(raw).split("|").map(str.trim)}else{()}
    let author(i)=[#text(size:11pt,people.at(i).name)#h(.3em)#text(size:9.5pt,ids.at(i,default:""))]
    let rule(z) = block(width:100%,inset:(bottom:1pt),above:0pt,below:0pt,
      if exists(z){z}else{box(height:13pt)})
    let r(k,z)=(align(left,k),rule(z))
    v(25pt)
    align(center,{
      mark(24pt,[中国地质大学（北京）],bold:true);v(45pt)
      mark(36pt,[大学生社会实践课],bold:true);v(54pt)
      mark(36pt,[调研报告],bold:true);v(82pt)
      mark(22pt,title,bold:true)
    })
    if exists(subtitle){ v(20pt);align(center,text(size:18pt,[——#subtitle])) }
    v(16pt)
    align(center,block(width:350pt,{
      set text(size:12pt)
      set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
      grid(columns:(80pt,1fr),align:left+top,row-gutter:4pt,
        ..r([团队编号：],field("team-code")),
        ..r([团队名称：],field("team-name")),
        ..r([团队队长：],if people.len()>0 {[#author(0) #h(.6em) #field("leader-college")]} else {[]}),
        ..r([团队成员：],if people.len()>1 {
          let members=range(1,people.len()).map(i=>author(i))
          grid(columns:(1fr,1fr),row-gutter:3pt,column-gutter:4pt,..members)
        } else {[]}),
        ..r([思政课教师：],field("class-teacher")),
        ..r([指导教师：],field("advisor")))
    }))
    v(1fr)
    align(center,text(size:16pt,if exists(field("date")) {field("date")} else {[　　年　　月]}))
    pagebreak(weak:true)
  }

  align(center,{
    v(24pt)
    image("school-wordmark.png",width:365pt)
    v(48pt)
    mark(36pt,practice,bold:true)
    v(72pt)
    table(columns:(116.75pt,230.95pt),align:center+horizon,inset:(x:10pt,y:11pt),
      stroke:(left:none,right:none,y:.5pt),
      table.cell(colspan:2,mark(22pt,[盲评基本信息],bold:true)),
      mark(10.5pt,[01 实践标题]),title,
      mark(10.5pt,[02 实践主题]),text(fill:red,weight:"bold",theme),
      mark(10.5pt,[03 团队队名]),field("team-name"),
      mark(10.5pt,[04 团队编号]),field("team-code"))
  })
  pad(left:21pt,{
    v(16pt)
    set par(leading:10.5pt,spacing:10.5pt,first-line-indent:0pt)
    [※备注：（线上提交盲审版报告时，以此页为首页）]
    parbreak()
    [(1) 盲评：为保证调研报告评审的公平性，报告内的团队信息（如姓名、学号、指导教师、思政课教师等）不得在本页和正文中显示；]
    parbreak()
    [(2) 填写：各团队团长需填写01、02、03、04；]
  })
  let abstract=slot("abstract")
  let keywords=field("keywords")
  if exists(abstract) or exists(keywords){
    pagebreak(weak:true)
    align(center,mark(15pt,[摘要],bold:true));v(8pt)
    abstract
    if exists(keywords) {parbreak();[关键词：#str(keywords).split(regex("[,，;；]")).map(str.trim).join("，")]}
  }
  let folio(n)=align(center,text(font:song,size:9pt,n))
  set page(footer:context folio(numbering("I",counter(page).get().first())),footer-descent:1.5mm)
  counter(page).update(1)
  v(34pt);align(center,mark(15pt,[目录],bold:true));v(18pt)
  let hn(..xs)={
    let a=xs.pos()
    let n=a.last()
    if a.len()==1 {numbering("一、",n)}
    else if a.len()==2 {[（#numbering("一",n)）]}
    else if a.len()==3 {[#n.]}
    else {[（#n）]}
  }
  set heading(numbering:hn)
  {
    set par(leading:10.5pt,spacing:10.5pt,first-line-indent:0pt,justify:false)
    outline(title:none,depth:3,indent:n=>24pt*n)
  }
  set page(
    header:align(center,{
      text(font:song,size:10.5pt,[#year 年大学生暑期社会实践调研报告]);v(1pt);line(length:100%,stroke:.5pt)
    }),
    header-ascent:5mm,
    footer:context folio(numbering("1",counter(page).get().first())))
  counter(page).update(1)
  v(14pt)
  show heading:it=>{
    let level=it.level
    let label=if it.numbering!=none {[#counter(heading).display(it.numbering)#h(.25em)]}else{[]}
    let line=mark((22pt,16pt,14pt,12pt).at(calc.min(level,4)-1),label+it.body,bold:true)
    block(above:10.5pt,below:10.5pt,sticky:true,width:100%,if level==1 {align(center,line)} else {line})
  }
  set figure.caption(separator:h(.6em))
  show figure.caption: set text(font:song,size:10.5pt)
  set figure(supplement:auto)
  show figure.where(kind:image):set figure(supplement:[图],numbering: n=>numbering("1-1",calc.max(1,counter(heading).get().first()),n))
  show figure.where(kind:image):it=>block(above:22.5pt,below:22.5pt,it)
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>numbering("1-1",calc.max(1,counter(heading).get().first()),n))
  show figure.where(kind:table):set figure.caption(position:top)
  show table: set text(font:song,size:10.5pt)
  show table: set par(leading:9.2pt,spacing:9.2pt,first-line-indent:0pt)
  show heading.where(level:1):it=>{
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  show math.equation.where(block:true):set math.equation(numbering:n=>[（#numbering("1-1",calc.max(1,counter(heading).get().first()),n)）])
  set footnote(numbering:n=>context {
    let notes=query(footnote)
    let ref=notes.at(n - 1,default:none)
    if ref==none {n} else {
      notes.slice(0,n).filter(f=>f.location().page()==ref.location().page()).len()
    }
  })
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level:1,numbering:none,[参考文献])
    set text(size:10.5pt)
    set par(leading:9.2pt,spacing:9.2pt,first-line-indent:0pt)
    render-bib(slots.bibliography)
  }
  if exists(slot("appendix")) {
    heading(level:1,numbering:none,[附录])
    slot("appendix")
  }
}
