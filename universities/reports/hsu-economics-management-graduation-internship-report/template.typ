#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let sf=(..latin-serif,..zh-serif)
  let p=(paper:"a4",margin:(left:80pt,right:85.3pt,top:72pt,bottom:72pt),header:none,footer:none)
  let x(c,size:14pt,b:false)=text(c,font:sf,size:size,weight:if b{"bold"}else{"regular"})
  let row(label,value)=grid(columns:(97pt,1fr),align:left+top,x(label,size:16pt),x(value,size:16pt))
  set document(title:meta.title,author:n)
  set text(font:sf,size:14pt,top-edge:1em,bottom-edge:0pt)
  set page(..p)
  set par(first-line-indent:(amount:21pt,all:true),leading:17.2pt,spacing:17.2pt,justify:true)
  page(..p,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
    v(8pt);x([附件4]);v(73pt)
    pad(left:20pt,align(center,x([黄山学院经济管理学院毕业实习报告],size:16pt,b:true)));v(70pt)
    let fields=(
      ([实 习 单 位：],safe("company_name")),
      ([学 生 姓 名：],n.join("、")),
      ([学　　　号：],safe("student_id")),
      ([专　　　业：],g("major")),
      ([指 导 教 师：],safe("supervisor")),
      ([提 交 日 期：],g("date")),
    )
    for (i,(k,v_)) in fields.enumerate(){
      if i>0{v(68pt)}
      if i>3{pad(left:31.5pt,row(k,v_))}else{row(k,v_)}
    }
  })
  v(8pt)
  pad(left:21pt,row([成　　　绩：],safe("grade")));v(308pt)
  {set par(first-line-indent:0pt);x([实习报告（#text([正文 ],fill:rgb("#ff0000"),weight:"bold")）])}
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    block(sticky:true,above:12pt,below:8pt,x(q+h.body,b:true))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set text(size:10.5pt)
  for (k,a) in (("introduction",[序言]),("company",[实习单位介绍]),("internship-period",[实习时间]),("location",[实习地点]),("body",if ("introduction","company","internship-period","location","reflection").any(has){[实习内容与过程]}else{none}),("reflection",[心得体会与收获])){
    if has(k){if k=="introduction"{let intro-content=s(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if not intro-titled{heading(a)};intro-content}else{if a!=none{heading(a)};s(k)}}
  }
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has("appendix"){heading([附录],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
