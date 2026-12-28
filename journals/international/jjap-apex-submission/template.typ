#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("competing-interests","competing-interests-blind"), ("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default: d)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let kind = g("article_type", d:"regular")
  let short = kind in ("jjap-letter","jjap-brief","apex-letter","comment")
  let mode = g("document_mode", d:"complete")
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let aff(a) = a.at("affiliation_list", default: ()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let all-units = authors.map(aff).flatten().dedup()
  let equal=g("equal_contributors").split(regex("[,，] *"))
  let arial=("Arial",)+latin-sans
  let times=("Times New Roman",)+latin-serif
  set document(title: if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  set page(paper:if g("paper_size")=="letter"{"us-letter"}else{"a4"},margin:(left:76.55pt,right:79.4pt,top:65.2pt,bottom:65.2pt),numbering:"1",number-align:bottom+center,footer-descent:5.5pt,footer:context align(center,text(size:11pt,counter(page).display("1"))))
  set text(font:times,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:7.5pt,all:false),leading:8.7pt,spacing:8.7pt,justify:true)
  let nums(..n)={let a=n.pos(); if a.len()==1{numbering("1.",..a)}else{numbering("1.1",..a)}}
  set heading(numbering:if short{none}else{nums})
  show heading: it=>context {
    let number=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    block(width:100%,sticky:true,above:12pt,below:6pt,{
      set par(first-line-indent:0pt,justify:false)
      if it.depth==1 {text(font:arial,size:14pt,weight:"bold",[#number#if has(number){h(.4em)}#it.body])}
      else {text(font:arial,size:if it.depth==2{12pt}else{11pt},weight:"bold",[#number#if has(number){h(.4em)}#it.body])}
    })
  }
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,{
    set text(font:times,size:12pt)
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    let n=it.counter.display(it.numbering)
    align(left,[#strong([#it.supplement #n#text(".")]) #it.body])
  })
  show figure:set block(above:8pt,below:8pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let part(k,title,label:true,numbered:false)={
    if has(s(k)){
      let c=s(k)
      let children=c.fields().at("children",default:(c,))
      if label and not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:if numbered and not short{nums}else{none},title)}
      if short and not label {
        show heading:h=>block(above:6pt,below:3pt,text(size:12pt,weight:"regular",h.body))
        c
      }else{c}
      parbreak()
    }
  }
  let bib()={
    let b=s("bibliography")
    let manual=s("bib_manual")
    if has(b) or has(manual){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:10pt,leading:5pt,entry-spacing:0pt,hanging-indent:18pt)}else{manual}
    }
  }
  let appendix()={
    if has(s("appendix")){
      let c=s("appendix")
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      c
      parbreak()
    }
  }
  if mode=="supplement"{
    if has(meta.title){block(below:12pt,text(font:arial,size:14pt,weight:"bold",meta.title))}
    appendix()
    part("supporting-information","Supplementary data")
    bib()
  }else{
    block(width:100%,{
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
      if has(meta.title){
        v(21.3pt)
        block(below:20pt,sticky:authors.len()>0,{
          set par(leading:10.15pt,spacing:10.15pt)
          text(font:arial,size:14pt,weight:"bold",meta.title)
        })
      }
      if authors.len()>0{
        let names=authors.enumerate().map(((i,a))=>{
          let marks=aff(a).map(u=>str(all-units.position(x=>x==u)+1)).join(",")
          [#a.name#if has(marks){super(marks)}#if a.at("corresponding",default:false){super("*")}#if str(i+1) in equal{super("†")}]
        })
        names.join(", ",last:", and ")
        parbreak()
        for (i,u) in all-units.enumerate(){[ #super(str(i+1))#u];parbreak()}
        let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
        if emails.len()==0{let all=authors.map(a=>a.at("email",default:"")).filter(has);if all.len()>0{emails=(all.first(),)}}
        if emails.len()>0{[*E-mail:* #emails.join("; ")];parbreak()}
        if authors.enumerate().any(((i,a))=>str(i+1) in equal){text(size:10pt,[† These authors contributed equally to this work.]);parbreak()}
        if has(g("present_address")){text(size:10pt,[Present address: #g("present_address")]);parbreak()}
      }
      if has(s("abstract")){v(12pt);s("abstract");parbreak()}
    })
    if has(s("body")) or ("introduction","experimental-section","results","discussion","conclusion").any(k=>has(s(k))){pagebreak(weak:true);v(if short{10.3pt}else{22.5pt})}
    part("introduction","Introduction",label:not short,numbered:true)
    part("experimental-section","Experimental methods",label:not short,numbered:true)
    if has(s("body")){
      if short{show heading:h=>block(above:6pt,below:3pt,text(size:12pt,weight:"regular",h.body));s("body")}
      else{s("body")}
      parbreak()
    }
    part("results","Results",label:not short,numbered:true)
    part("discussion","Discussion",label:not short,numbered:true)
    part("conclusion","Conclusion",label:not short,numbered:true)
    if named{part("acknowledgements","Acknowledgments");part("funding","Funding");part("author-contributions","Author contributions")}
    part("data-availability","Data availability")
    part("competing-interests","Conflict of interest")
    if not short or mode=="complete"{appendix()}
    bib()
    for (key,title) in (("figure-legends","Figure captions"),("tables","Tables"),("figures","Figures")){
      if has(s(key)){pagebreak(weak:true);part(key,title)}
    }
    if mode=="complete" and has(s("supporting-information")){pagebreak(weak:true);part("supporting-information","Supplementary data")}
  }
}
