#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind==true
  let people=if blind {()} else {meta.authors}
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x!=none and x!="" and x!=[]
  let private(k)=if blind {""}else{field(k)}
  let title=meta.title
  let project=if filled(field("project-name")) {field("project-name")}else{title}
  let lead=if people.len()>0 {people.first().name}else{""}
  let docs(k)=if filled(private(k)){private(k).split("|")}else{()}
  let matrix(k)=if filled(private(k)){private(k).split("||").map(x=>x.split("|"))}else{()}
  let ids=docs("roster-ids")
  let units=docs("roster-colleges")
  let classes=docs("roster-classes")
  let roles=docs("roster-roles")
  let teachers=matrix("instructors")
  let costs=matrix("expenses")
  let title-kind=field("project-type")
  let word=(left:25mm,right:25mm,top:25mm,bottom:25mm)
  let c(font,size,src,weight:"regular")=text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,src)
  let dark(n,s)=c(zh-sans,n,s)
  let ctr(n,s)=align(center,dark(n,s))
  set document(title:title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:word,header:none,footer:none,numbering:none)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,justify:true,first-line-indent:(amount:2em,all:true))
  let boxmark(active)=box(width:8pt,height:8pt,stroke:.5pt,fill:if active {black}else{none})
  let types=(
    [校级#h(2pt)#boxmark(title-kind=="university")],
    [院级#h(2pt)#boxmark(title-kind=="college")],
    [自选#h(2pt)#boxmark(title-kind=="independent")],
  ).join(h(12pt))
  let cover-row(label,value)=(
    box(height:50pt,align(left+horizon,dark(16pt,label))),
    block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),above:0pt,below:0pt,
      if filled(value){dark(16pt,value)}else{box(height:16pt)}),
  )
  {
    set par(first-line-indent:0pt,justify:false)
    c(zh-fangsong,12pt,[附件3：])
    v(22pt);ctr(22pt,[#field("year") 年])
    v(46pt);ctr(22pt,[成都大学思想政治理论课社会实践])
    v(94pt);ctr(26pt,[项目总结])
    v(88pt)
    align(center,block(width:389.85pt,{
      grid(columns:(116.05pt,1fr),align:left+horizon,row-gutter:4pt,
        ..cover-row([项目名称:],project),
        ..cover-row([项目类别],types),
        ..cover-row([所在学院:],private("college")),
        ..cover-row([项目组长:],lead),
        ..cover-row([联系电话:],private("contact")))
    }))
    v(1fr)
    ctr(14pt,[成都大学思想政治理论课领导小组办公室 制])
  }
  pagebreak(weak:true)
  let cell(k,..xs)=table.cell(..xs,dark(10.5pt,k))
  let sub-head(s)=ctr(16pt,s)
  {
    set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
    let gridstroke=.45pt+black
    let dims=(x:5pt,y:6pt)
    let h(s)=cell(s)
    sub-head([社会实践项目基本情况])
    v(8pt)
    table(columns:(44pt,60pt,1fr,75pt,104pt),stroke:gridstroke,inset:dims,align:center+horizon,
      cell([团队#linebreak()情况],rowspan:3),
      h([项目名称]),h(project),h([项目人数]),h(if blind {""}else if people.len()>0{str(people.len())}else{""}),
      h([实践地址]),h(private("location")),h([活动起止时间]),h(private("period")),
      h([项目主题]),h(field("theme")),h([实践单位]),h(private("host-unit")))
    let tab-block(left,heads,rows,cols) = {
      table(columns:cols,stroke:gridstroke,inset:dims,align:center+horizon,
        cell(left,rowspan:rows.len()+1),
        ..heads.map(h),
        ..rows.map(x=>x.map(h)).flatten())
    }
    v(2pt)
    let trows=if teachers.len()>0 {teachers.map(row=>range(4).map(i=>row.at(i,default:"")))}else{(("","","",""),)}
    tab-block([指导#linebreak()教师],([姓名],[所在单位部门],[职称（职务）],[联系电话]),trows,(44pt,62pt,1fr,100pt,105pt))
    v(2pt)
    tab-block([项目#linebreak()组长],([姓名],[学号],[所在学院],[所在班级]),
      ((lead,ids.at(0,default:""),units.at(0,default:private("college")),classes.at(0,default:"")),),(44pt,62pt,1fr,100pt,105pt))
    v(2pt)
    let rows=if not blind and people.len()>0 {
      people.enumerate().map(((i,p))=>(ids.at(i,default:""),p.name,units.at(i,default:""),classes.at(i,default:""),roles.at(i,default:"")))
    } else {(("","","","",""),)}
    table(columns:(80pt,72pt,1fr,91pt,105pt),stroke:gridstroke,inset:dims,align:center+horizon,
      table.header(cell([项目团队成员],colspan:5),h([学号]),h([姓名]),h([所在学院]),h([所在班级]),h([在项目组中的分工])),
      ..rows.map(x=>x.map(h)).flatten())
    v(2pt)
    let erows=if costs.len()>0 {costs.map(row=>range(3).map(i=>row.at(i,default:"")))}else{(("","",""),)}
    table(columns:(44pt,1fr,91pt,103pt),stroke:gridstroke,inset:dims,align:center+horizon,
      cell([经费使用情况],rowspan:erows.len()+2),
      h([项目]),h([经费小计]),h([备注]),
      ..erows.map(x=>x.map(h)).flatten(),
      h([合计]),h(private("expense-total")),h([大写 #private("expense-uppercase")]))
  }

  set page(footer:context {
    let number=counter(page).get().first()
    if number>1 {ctr(9pt,[－ #number －])}
  },footer-descent:9pt)
  counter(page).update(1)
  let authorline(t)=block(width:100%,above:4pt,below:4pt,align(center,{
    set par(leading:12pt,spacing:12pt,first-line-indent:0pt,justify:false)
    c(zh-kai,12pt,t)
  }))
  block(width:100%,above:0pt,below:8pt,sticky:true,align(center,{
    set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
    dark(20pt,title)
  }))
  if not blind {
    if filled(lead){
      authorline([项目负责人：#if filled(private("college")) {private("college")+ "，"}#lead])
    }
    if teachers.len()>0 {authorline([指导教师：#teachers.map(x=>x.first()).filter(filled).join("、")])}
  }
  if filled(slot("abstract")) {
    set par(leading:10pt,spacing:10pt,first-line-indent:0pt)
    [#dark(12pt,[摘要：])#slot("abstract")]
  }
  if meta.keywords_list.len()>0 {
    set par(leading:10pt,spacing:10pt,first-line-indent:0pt)
    [#dark(12pt,[关键词：])#meta.keywords_list.join("、")]
  }
  let hn(..x)={
    let v=x.pos()
    let k=v.last()
    if v.len()==1 {numbering("一、",k)}
    else if v.len()==2 {[（#numbering("一",k)）]}
    else if v.len()==3 {[#k.]}
    else {[（#k）]}
  }
  set heading(numbering:hn)
  show heading:it=>{
    let intro=it.level==1 and it.body==[引言]
    let unnum=it.numbering==none or intro or (it.level==1 and it.body in ([结论],[结语]))
    let n=if unnum {[]}else{counter(heading).display(it.numbering)}
    if unnum and it.numbering!=none {counter(heading).update((k,..rest)=>(calc.max(0,k - 1),))}
    let npt=if it.level==1 and not intro {14pt}else{12pt}
    block(width:100%,sticky:true,above:if it.level==1 {16pt}else{10pt},below:10pt,{
      set par(leading:22pt - npt,spacing:22pt - npt,first-line-indent:0pt)
      c(if it.level==1{zh-sans}else{zh-serif},npt,n+it.body)
    })
  }
  show figure.where(kind:image):set figure(supplement:[图片])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.where(kind:image):set block(above:22pt,below:22pt)
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level:1,numbering:none,[参考文献])
    render-bib(slots.bibliography)
  }
  let has-evidence=filled(slot("appendix")) or (not blind and ("practice-photos","practice-video","practice-news").any(k=>filled(slot(k))))
  if has-evidence {
    pagebreak(weak:true)
    ctr(20pt,[社会实践支撑材料附录])
    if filled(slot("appendix")) {v(11pt);slot("appendix")}
    if not blind {
      for (idx,entry) in (("practice-photos","实践过程照片"),("practice-video","视频截图"),("practice-news","项目团队发新闻稿等宣传证明截图")).enumerate() {
        let (k,label)=entry
        let vd=k=="practice-video" and ("video-title","video-platform","video-summary").any(z=>filled(private(z)))
        if filled(slot(k)) or vd {
          heading(level:1,numbering:none,[附件#(idx+1)：#label])
          slot(k)
          if vd {
            [(1) 视频名称：#private("video-title")];parbreak()
            [(2) 视频发布平台：#private("video-platform")];parbreak()
            [(3) 视频内容简介：#private("video-summary")]
          }
        }
      }
    }
  }
}
