#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none {d}else{v}}
  let s(k,d:[])={let v=slots.at(k,default:d);if v==none {d}else{v}}
  let has(x)=x!=[] and x!=[ ] and x!=""
  let blind=m("is_blind",d:false)
  let authors=if blind {()}else{m("authors",d:())}
  let names=authors.map(x=>x.at("name",default:"")).filter(has)
  let title=m("title")
  let abs=s("abstract")
  let private(k)=if blind {""}else{m(k)}
  let leader=names.first(default:"")
  let rows=range(12).map(i=>{
    let a=authors.at(i,default:(:))
    let school=a.at("affiliation_list",default:()).map(f=>f.at("name",default:"")).filter(has).join("；")
    if i>=10 or not has(a.at("name",default:"")) {("","","","")}
    else {
      let ix=str(i+1)
      (a.name,school,if i==0 {private("leader-id")}else{private("member-"+ix+"-id")},private("member-"+ix+"-year"))
    }
  })
  let bib=s("bibliography")
  let cn=zh-serif
  let flat(x,f:cn,z:12pt,b:false)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:if b {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    x
  }
  let heading-label(x)=flat(x,z:12pt,b:true)
  set document(title:title,author:names)
  set page(paper:"a4",margin:25mm)
  let covf(x,z:14pt,f:cn)={
    set text(font:f,size:z,top-edge:z,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    x
  }
  let field(k,value,w:220pt,x:71.73pt)=pad(left:x,grid(columns:(70pt,w),align:(left+top,left+top),
    covf([#k：]),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),if has(value){covf(value)}else{v(14pt)})
  ))
  v(31pt)
  align(center,image("wordmark.png",width:292.05pt,alt:"北京交通大学"))
  v(27pt)
  align(center,covf([2026年“交通强国”类专题实践文字报告],z:16pt,f:zh-fangsong))
  v(25pt)
  {
    set block(spacing:4pt)
    field("实践团名",private("team"))
    field("实践选题",m("topic"))
    field("实践题目",title,w:300pt)
    field("指导教师",private("advisor"),x:89.23pt)
    field("团长姓名",leader,w:100pt)
    field("团长学号",private("leader-id"))
    field("联系电话",private("phone"))
    pad(left:89.23pt,covf([成员信息：（成员信息包含团长）]))
  }
  {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    align(center,table(
      columns:(1011fr,1211fr,1429fr,838fr,1022fr,1211fr,1644fr,920fr),
      inset:(x:3pt,top:2.3pt,bottom:6pt),align:left+top,stroke:.5pt,
      table.header(..([姓名],[学院],[学号],[年级],[姓名],[学院],[学号],[年级]).map(v=>text(size:12pt,top-edge:12pt,bottom-edge:0pt,v))),
      ..rows.chunks(2).map(pair=>pair.flatten().map(x=>[#x])).flatten(),
    ))
  }
  v(11pt)
  align(center,covf([北京交通大学],z:16pt,f:zh-sans))
  v(7pt)
  if has(m("date")){align(center,covf(m("date"),z:16pt,f:zh-sans))}
  pagebreak(weak:true)
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:(..ns)=>{
    let vals=ns.pos()
    if vals.len()==1 {numbering("一、",vals.first())}
    else if vals.len()==2 {numbering("（一）",vals.last())}
    else if vals.len()==3 {numbering("1.",vals.last())}
    else {numbering("（1）",vals.last())}
  })
  show heading: h=>{
    let n=if h.numbering==none {[]}else{counter(heading).display(h.numbering)}
    block(width:100%,sticky:true,above:6pt,below:6pt,flat([#n #h.body],f:if h.level==1 {zh-sans}else{cn},b:h.level>1))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell: set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell: set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {let gap=text.size+par.leading; if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}}
  show figure.caption:set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  block(width:100%,sticky:true,below:12pt,align(center,flat(title,z:18pt,b:true)))
  if has(abs){
    block(width:100%,sticky:true,heading-label([摘要]))
    abs
  }
  s("body")
  if has(bib) {
    heading(numbering:none,outlined:false,[参考文献])
    render-bib(bib,size:12pt,leading:6pt,entry-spacing:6pt)
  }
}
