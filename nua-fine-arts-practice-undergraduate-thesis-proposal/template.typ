#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.at("is_blind", default:false)
  let names = if blind { () } else { meta.authors.map(a=>a.name) }
  let get(k) = meta.at(k, default:"")
  let pv(k) = if blind { "" } else { get(k) }
  let slot(k) = { let c = slots.at(k,default:[]); if c == none { [] } else {c} }
  let br() = pagebreak(weak:true)
  let border=.5pt
  let footer = context align(center,move(dx:2.5pt,dy:0pt,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set document(title:meta.title, author:names)
  set page(paper:"a4",margin:(left:64.8pt,right:60.2pt,top:63.2pt,bottom:77pt),header:none,footer:footer)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,justify:true)
  set heading(numbering:(..nn)=>{let n=nn.pos(); if n.len()<=3{numbering("1.1",..n)}else{[（#numbering("1.1",..n)）]}})
  show figure.where(kind:image):set block(above:15.6pt,below:15.6pt)
  let underline(c,w) = block(width:w,above:0pt,below:0pt,stroke:(bottom:.5pt),text(size:15pt,c))
  {
    set par(leading:1pt, spacing:1pt, justify:false)
    v(49.7pt)
    align(center,image("wordmark.png",width:187.5pt))
    v(14.3pt)
    align(center,text(font:zh-sans,size:24pt,weight:"bold",tracking:3.4pt)[本科生毕业论文开题报告])
    v(132pt)
    pad(left:9.2pt,grid(columns:(45pt,1fr),align:bottom,text(size:15pt)[选题：],underline(meta.title,397.5pt)))
    v(76pt)
    let info(k,c,wide:false) = {
      pad(left:118.2pt,grid(columns:(if wide {125pt}else{72.6pt},1fr),align:bottom,
        text(size:15pt,k),underline(c,if wide {105pt}else{157.5pt})))
      v(14pt)
    }
    info([学　　院],[美术学院])
    info([专　　业],get("major"))
    info([学　　号],pv("student_id"))
    info([姓　　名],names.join("、"))
    info([指导教师（职称）],pv("supervisor"),wide:true)
    v(1fr)
    align(center,text(size:15pt)[南京艺术学院教务处制])
    v(16pt)
    align(center,text(size:15pt,if get("cover_date")=="" { [　　年　　月　　日填] } else { [#get("cover_date")填] }))
    v(44pt)
  }
  let framed(label,c,minh) = context {
    let y=3pt
    let cont={ block(sticky:true,above:0pt,below:3pt,text(weight:"bold",label)); c }
    let hh=measure(block(width:459pt,above:0pt,below:0pt,cont)).height
    block(width:100%,above:0pt,below:0pt,inset:(x:5.5pt,y:y),stroke:border,breakable:true,{cont; if hh < minh - 2*y {v(minh - 2*y - hh)}})
  }
  br()
  framed([选题：],meta.title,54.5pt)
  framed([选题的目的与意义：],slots.body,311.4pt)
  framed([前期准备情况（包括资料准备）：],slot("preparation"),342.7pt)
  br()
  {
    set page(margin:(left:62.6pt,right:61.7pt,top:77.5pt,bottom:77pt))
    framed([毕业论文提纲（包括主要观点、思路、结构、工作计划等）：],slot("proposal_outline"),703.5pt)
  }
  if not blind {
    br()
    set page(margin:(left:63.3pt,right:61.7pt,top:63.2pt,bottom:77pt))
    let review(label,sign,h) = block(width:100%,above:0pt,below:0pt,stroke:border,
      inset:(x:5.5pt,y:3pt),breakable:false,{
        text(weight:"bold",label); v(h - 47pt)
        pad(left:if sign==[指导教师签名：]{204pt}else{142pt},[#sign#box(stroke:(bottom:.5pt),width:89pt,[])])
        v(1.5pt); align(right)[　　年　　月　　日]
      })
    review([指导教师意见：],[指导教师签名：],336.3pt)
    review([开题报告指导小组意见：],[开题报告指导小组组长签名：],374.9pt)
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) { br(); text(weight:"bold")[参考文献]; render-bib(slots.bibliography) }
  if slot("appendix")!=[] { br(); text(weight:"bold")[附录]; slot("appendix") }
}
