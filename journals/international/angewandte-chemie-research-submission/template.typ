#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults
  let si=meta.at("output_part",default:"article")=="supporting"
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.2pt,spacing:6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:if h.depth==1{12pt}else{8pt},below:5pt,sticky:true,
    text(size:if h.depth==1{13pt}else{11pt},weight:"bold",style:if h.depth>=3{"italic"}else{"normal"},h.body))
  let section(s,x)={
    heading(level:1,outlined:false,s)
    x
  }
  set math.equation(numbering:"(1)",number-align:end)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption.where(position:top):c=>block(sticky:true,c)
  show table:t=>block(breakable:t.children.len()>24,stroke:(bottom:.5pt),t)
  set table(stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:5pt,y:3pt))
  show footnote.entry:set text(size:9pt)
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{34,}"):p=>p.text.clusters().chunks(10).map(x=>x.join()).join(sym.zws);l}
  {
    if si{block(below:8pt,text(size:14pt,weight:"bold")[Supporting Information])}
    block(below:10pt,text(size:16pt,weight:"bold",meta.title))
    if people.len()>0{
      let corresponding(a)=a.at("corresponding",default:a.at("email",default:"")!="")
      block(below:6pt,people.map(a=>[
        #a.name#if corresponding(a){super([\*])}#if a.at("equal-contribution",default:false){super([+])}#if a.at("death-note",default:"")!=""{footnote(a.at("death-note"),numbering:_=>[†])}
      ]).join(", "))
      let groups=people.map(a=>a.at("affiliation",default:"")).filter(x=>x!="").dedup()
      let addresses=slots.at("author-addresses",default:[])
      if addresses!=[]{block(below:8pt,text(size:10pt,addresses))}
      else{
        for group in groups{
          let who=people.filter(a=>a.at("affiliation",default:"")==group)
          let email=who.filter(a=>corresponding(a)).map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
          block(below:4pt,text(size:10pt,[#who.map(a=>a.name).join(", ")#linebreak()#group#if email.len()>0{[#linebreak()E-mail: #email.join("; ")]}]))
        }
        let unaffiliated=people.filter(a=>a.at("affiliation",default:"")=="" and corresponding(a)).map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
        if unaffiliated.len()>0{block(text(size:10pt)[E-mail: #unaffiliated.join("; ")])}
      }
      if "dedication" in slots{block(above:7pt,below:7pt,emph(slots.dedication))}
    }
  }
  if si{
    outline(title:[Table of Contents],depth:3)
    pagebreak(weak:true)
  }else if "abstract" in slots{block(above:8pt,below:10pt,[#strong[Abstract:] #slots.abstract])}
  slots.body
  if "appendix" in slots{slots.appendix}
  if not si{
    if "supporting-note" in slots{section([Supporting Information],slots.at("supporting-note"))}
    if not meta.is_blind{
      let ack=(slots.at("acknowledgements",default:[]),slots.at("funding",default:[])).filter(x=>x!=[])
      if ack.len()>0{section([Acknowledgements],ack.join(parbreak()))}
      if "conflict-of-interest" in slots{section([Conflict of Interest],slots.at("conflict-of-interest"))}
    }
    if "data-availability" in slots{section([Data Availability Statement],slots.at("data-availability"))}
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading(level:1,outlined:false)[References]
    render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt)
  }
  if not si{
    let g=slots.at("toc-graphic",default:[])
    let t=slots.at("toc-text",default:[])
    if g!=[] or t!=[]{
      pagebreak(weak:true)
      heading(level:1,outlined:false)[Table of Contents Entry]
      if g!=[]{
        let wide=meta.at("toc_landscape",default:false)
        let w=if wide{115mm}else{55mm}
        let h=if wide{25mm}else{50mm}
        set image(width:100%,height:100%,fit:"contain")
        show figure:f=>f.body
        block(width:w,height:h,clip:true,g)
      }
      if t!=[]{block(width:115mm,above:8pt,t)}
      if meta.keywords_list.len()>0{
        block(above:5pt,[#strong[Keywords:] #meta.keywords_list.sorted(key:lower).join("; ")])
      }
    }
  }
}
