#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"submission")
  let named = not meta.is_blind and (mode in ("submission","complete","title-page","cover","manuscript"))
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)}
    else if has(s("bib_manual")){s("bib_manual")}
  }
  let declarations()={
    field([CRediT authorship contribution statement],s("credit"))
    field([Author contributions],s("author-contributions"))
    field([Funding],s("funding"))
    field([Declaration of competing interests],s("conflict-of-interest"))
    field([Ethical approval],s("ethics"))
    field([Informed consent],s("consent"))
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    field([Acknowledgements],s("acknowledgements"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    pair([Running head],meta.at("running_title",default:""))
    pair([Word count],meta.at("word_count",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
    for a in authors {
      a.name
      parbreak()
      for u in units(a){u;parbreak()}
      if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
    }
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address")) {pair(label,meta.at(k,default:""))}
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=(([Objective], ("abstract-background","abstract-objective")), ([Design], ("abstract-design",)), ([Methods], ("abstract-methods",)), ([Results], ("abstract-results",)), ([Conclusions], ("abstract-discussion","abstract-conclusions")))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
  }
  let body-part()={
    field([Introduction],s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Methods],s("methods"))
    field([Ethics approval],s("anonymous-ethics"),level:if has(s("methods")){2}else{1})
    field([Informed consent],s("anonymous-consent"),level:if has(s("methods")){2}else{1})
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Strengths and limitations],s("limitations"),level:if has(s("discussion")){2}else{1})
    field([Conclusions],s("conclusions"))
    field([Implications],s("implications"))
  }
  let capture-art(body,only:false)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only {[#f.supplement #if num!=none {num} #if f.kind==table{[appears after References.]}else{[is supplied separately. Select Export mode → Separate figures.]}]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,num:none,supplement:[Table]))<submission-art>#if not only {[Unnumbered table appears after References.]}])
    if only {
      show text:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      body
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:5pt,sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends {caption}else if kind==table {caption;item.body}else{align(center,item.body);caption}
      if kind==image and (legends or mode=="figures"){alt-line(item.body,item.title)}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let parts=if doc.func()==[].func(){doc.children}else{(doc,)}
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{let n=nums.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}},supplement:[Appendix])
    let k=0
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    reset()
    for part in parts{
      if part.func()==heading and part.depth==1{k+=1;reset();part}
      else{
        let i=calc.max(k,1)
        set figure(numbering:n=>numbering("A.1",i,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i,n))])
        part
      }
    }
    parbreak()
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="title-page"{titlepage()}
  else if mode=="graphical"{{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    capture-art({for k in ("introduction","conceptual-framework","methods","anonymous-ethics","anonymous-consent","body","results","discussion","limitations","conclusions","implications") {s(k)}},only:true)
    if mode=="figures"{replay(image);field([Figures],s("figures"))}
    else{replay(table);field([Tables],s("tables"))}
  }else{
    if named{titlepage(with-declarations:false)}else if has(meta.title){block(width:100%,strong(meta.title))}
    abstract-part()
    field([Significance statement],s("significance-statement"))
    if ("introduction","conceptual-framework","methods","anonymous-ethics","anonymous-consent","body","results","discussion","limitations","conclusions","implications").any(k=>has(s(k))){capture-art(body-part())}
    if named{declarations()}
    refs()
    replay(table)
    field([Tables],s("tables"))
    capture-art(s("figures"),only:true)
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none)[Figure captions]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    field([Alt text],s("figure-alt-text"))
    if mode=="complete"{replay(image)}
    else if has(s("figures")){[Figures are submitted separately. Select Export mode → Separate figures.]}
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
    }
    if has(s("graphical-abstract")){if mode=="complete"{{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}else{[Graphical abstract is submitted separately. Select Export mode → Graphical abstract.]}}
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
