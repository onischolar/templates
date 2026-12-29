#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let serif=latin-serif+zh-serif
  let blind=meta.is_blind
  let get(k)=meta.at(k,default:"")
  let private(k)=if blind {""}else{get(k)}
  let names=if blind {()}else{meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(x:89.85pt,y:72pt),header:none,footer:none)
  set document(title:meta.title,author:names)
  set page(..paper)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:24.7pt,spacing:24.7pt)
  let plain(c)={set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);c}
  let mid(c)=align(center,plain(c))
  let bold(c,size:14pt)=text(font:serif,size:size,weight:"bold",c)
  let pos(x,y,w,c)=place(top+left,dx:x - 89.85pt,dy:y - 72pt,block(width:w,c))
  let fit(w,limit,c)=context {
    let sizes=(14pt,13pt,12pt,11pt,10pt,9pt,8pt,7pt)
    let sz=sizes.find(s=>measure(text(size:s,c),width:w).height<=limit)
    mid(text(size:if sz==none{7pt}else{sz},c))
  }
  page(..paper,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    pos(89.85pt,71.95pt,415.6pt,image("wordmark.png",alt:"温州理工学院校徽及中英文校名",width:415.6pt,height:215.3pt))
    pos(89.85pt,339.3pt,415.6pt,mid(bold([本科毕业设计（论文）],size:26pt)))
    pos(89.85pt,433pt,415.6pt,mid(bold([文献综述],size:26pt)))
    let fields=(
      ([题　　目：],meta.title),([学　　院：],get("school")),
      ([专　　业：],get("major")),([班　　级：],private("student_class")),
      ([姓　　名：],names.join("、")),([学　　号：],private("student_id")),
      ([指导教师：],private("advisor")),([职　　称：],private("advisor_rank")),
    )
    for (i,(l,v)) in fields.enumerate(){
      let y=548.3pt + i*34pt
      pos(127.9pt,y,80pt,bold(l,size:15pt))
      pos(215.9pt,y + 19.1pt,264.6pt,line(length:100%,stroke:1.5pt))
      pos(215.9pt,y - 8pt,264.6pt,fit(264.6pt,24.5pt,v))
    }
  })
  let footer=context{
    let q=query(<wzut-literature-start>)
    if q.len()>0{mid(text(size:9pt,font:latin-serif,str(here().page() - q.first().location().page() + 1)))}
  }
  set page(footer:footer,footer-descent:35%)
  [#metadata(none)<wzut-literature-start>]
  v(5.7pt)
  block(sticky:true,width:100%,above:0pt,below:28pt,mid(bold(meta.title,size:18pt)))
  set heading(numbering:(..nums)=>nums.pos().map(str).join("."))
  show heading: it=>context {
    let num=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    let size=if it.level==1{14pt}else{12pt}
    block(width:100%,sticky:true,above:14pt,below:14pt,plain(bold(num + it.body,size:size)))
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {set block(above:9pt, below:9pt);f}
    else {set place(clearance:calc.max(9pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:9pt,below:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  slots.body
  if (slots.at("bibliography", default: none) not in (none, [], [ ])){
    heading(numbering:none,outlined:false,[参考文献])
    plain(render-bib(slots.bibliography,size:10.5pt,leading:9pt,entry-spacing:9pt))
  }
}
