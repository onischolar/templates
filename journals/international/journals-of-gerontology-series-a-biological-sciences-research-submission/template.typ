#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)={
    oni-figure-layout(p)
    if p.kind==image{alt-line(p.body,p.title)}
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(if meta.is_blind and k in ("consent","ethics","funding-role","ai-disclosure") {k+"-blind"} else {k}, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let mode=meta.at("document_mode", default:"manuscript")
  let named=not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors=if named { meta.authors } else { () }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false, first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3).or(heading.where(level:4)):set text(style:"italic",weight:"bold")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(stroke:(x,y)=>if y==0{(top:0.6pt,bottom:0.6pt)}else{none},inset:(x:5pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  let field(label,value,level:1) = if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value) = if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    if has(s("bibliography")) { render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in) }
    else { s("bib_manual") }
  }
  let title-page() = {
    set par(first-line-indent:0pt)
    if has(meta.title) { block(width:100%,below:15.6pt,sticky:true,align(center,text(weight:"bold",meta.title))) }
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) { [, #degree] }]
        parbreak()
        for u in units(a) { u; parbreak() }
        if a.at("corresponding",default:false) {
          pair([Correspondence],a.at("email",default:""))
          pair([Address], meta.at("correspondence_address", default: ""))
        }
      }
    }
    pair([Main text word count], meta.at("word_count", default: ""))
    pair([Reference count], meta.at("reference_count", default: ""))
    pair([Data elements], meta.at("figure_table_count", default: ""))
  }
  let abs-keys=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
  let abs-present=abs-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or has(meta.at("trial_registration",default:""))
  let beyond-abs=("body","introduction","methods","results","discussion","conclusions","bibliography","bib_manual","appendix","supplementary","supplementary-references","figures","tables","figure-legends","graphical-abstract","graphical-abstract-text").any(k=>has(s(k)))
  let abstract-block() = {
    set par(first-line-indent:0pt)
    if abs-keys.any(k=>has(s(k))) {
      heading[Abstract]
      if meta.at("section",default:"biological")=="medical"{
        if has(s("abstract")){s("abstract");parbreak()}
        pair([Background],("abstract-background","abstract-objective").filter(k=>has(s(k))).map(s).join([ ]))
        pair([Methods],s("abstract-methods"));pair([Results],s("abstract-results"))
        pair([Conclusions],("abstract-conclusion","abstract-conclusions").filter(k=>has(s(k))).map(s).join([ ]))
      }else{{show parbreak:[ ];abs-keys.filter(k=>has(s(k))).map(s).join([ ])}}
      parbreak()
    }
    pair([Trial registration], meta.at("trial_registration", default: ""))
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
  }
  let methods-extra() = {
    for (k,l) in (("ethics",[Ethical approval]),("consent",[Informed consent]),("funding-role",[Role of the Funding Source]),("ai-disclosure",[AI disclosure])){
      field(l,s(k),level:2)
    }
  }
  let sections()={
    let ordered=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("limitations",[Limitations]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)={
      if h==none{return ()}
      let l=lower(h.body.at("text",default:""))
      if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
      if l in ("discussion and conclusions","discussion and conclusion"){return ("discussion","conclusions")}
      let alias=(background:"introduction",introduction:"introduction",method:"methods",methodology:"methods",methods:"methods","materials and methods":"methods","patients and methods":"methods",results:"results",discussion:"discussion",limitations:"limitations",conclusion:"conclusions",conclusions:"conclusions")
      let k=alias.at(l,default:none)
      if k==none{()}else{(k,)}
    }
    let body=s("body")
    let (groups,group)=((),(head:none,items:()))
    for n in if has(body){body.at("children",default:(body,))}else{()}{
      if n.func()==heading and n.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:n,items:())
      }else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    let methods-seen=false
    for (gi,g) in groups.enumerate(){
      let matched=match-head(g.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
        for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and has(s(k)){heading(l);s(k);if k=="methods"{methods-extra();methods-seen=true};parbreak();emitted.push(k)}}
      }
      if g.head!=none{g.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      g.items.join()
      if "methods" in matched{methods-extra();methods-seen=true}
      emitted+=matched
      parbreak()
    }
    for (k,l) in ordered{if k not in emitted and has(s(k)){heading(l);s(k);if k=="methods"{methods-extra();methods-seen=true};parbreak();emitted.push(k)}}
    if not methods-seen{methods-extra()}
  }
  let body-content()={sections();if named{field([Author Notes],s("author-notes"))};s("tables");s("figures")}
  let art-data(f,n)=context{
    let p=oni-parts(f)
    if p==none{return}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gerona-art>])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      art-data(f,n)
      if not source-only{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[is presented after the reference list.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<gerona-art>
      #if not source-only{block(width:100%,above:6pt,[[Unnumbered table] is presented after the reference list.])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gerona-source-note>])}
      content
    }else{content}
  }
  show footnote.entry:e=>context if not query(<gerona-table-note>).any(m=>m.value.loc==e.note.location()) and (mode!="artwork" or not query(<gerona-source-note>).any(m=>m.value==e.note.location())){e}
  let table-with-notes(body,i,note:none)={
    counter("local-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("local-table-note").step()
        context{
          let n=counter("local-table-note").get().first()
          [#super(numbering("a",n))#metadata((table:i,mark:numbering("a",n),loc:f.location(),body:f.body))<gerona-table-note>]
        }
      };body}
      if note!=none{block(above:lead,note)}
      context for item in query(<gerona-table-note>).filter(m=>m.value.table==i){block(width:100%,above:lead,[#super(item.value.mark) #item.value.body])}
    }
  }
  let replay(kind,legends:false)=context{
    for (i,p) in query(<gerona-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if kind==table or (i>0 and not legends){pagebreak(weak:true)}
      let cap=if p.n!=none{block(width:100%,above:lead,below:lead,sticky:kind==table or p.translated!=none or p.note!=none,[*#p.supplement #p.n. #p.title*])}else{p.title}
      if kind==table{
        cap
        if p.translated!=none{block(sticky:true,p.translated)}
        table-with-notes(p.body,i,note:p.note)
        p.footnotes
      }else{
        if not legends{align(center,p.body)}
        if legends or mode in ("complete","artwork"){
          cap
          if p.translated!=none{block(above:lead,below:lead,sticky:p.note!=none,p.translated)}
          if kind==image{alt-line(p.body,p.title)}
          if p.note!=none{block(above:lead,below:lead,p.note)}
          p.footnotes
        }
      }
    }
  }
  let supplements() = {
    if has(s("appendix")) { context {
      let previous=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering: (..ns) => numbering("A.1", ..ns.pos()), supplement:[Appendix])
      let doc=s("appendix")
      if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1) { heading[Appendix] }
      doc
      counter(heading).update(previous)
    } }
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let artwork() = {capture(body-content(),source-only:true);replay(table);replay(image);field([Figure legends],s("figure-legends"))}
  if mode=="title-page" { title-page() }
  else if mode=="cover" { title-page(); field([Cover letter], s("cover-letter")) }
  else if mode=="supplement" {
    set text(size:10pt)
    set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
    show heading.where(level:1):set text(size:12pt,weight:"bold")
    show heading.where(level:2):set text(size:10pt,weight:"bold")
    show table.cell:set text(font:("Arial",)+latin-sans,size:10pt)
    show table.cell:set par(leading:2pt,spacing:2pt)
    show figure.caption:set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
    show figure.caption:set par(leading:2pt,spacing:2pt)
    show figure.where(kind:image): set figure(supplement:[eFigure],numbering:"1")
    show figure.where(kind:table): set figure(supplement:[eTable],numbering:"1")
    heading[Supplementary material]
    supplements()
    refs()
  } else if mode=="artwork" { artwork() }
  else if mode=="graphical" {
    {show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}
    if has(s("graphical-abstract-text")) { s("graphical-abstract-text") }
  } else {
    title-page()
    if abs-present or beyond-abs { pagebreak(weak:true) }
    abstract-block()
    if abs-present and beyond-abs { pagebreak(weak:true) }
    capture(body-content())
    if named {
      field([Previous presentations], s("previous-presentation"))
      field([Preprint], s("preprint"))
      field([Funding], s("funding"))
      field([Conflict of interest], s("conflict-of-interest"))
      field([Data availability], s("data-availability"))
      field([Author contributions], s("author-contributions"))
      field([CRediT], s("credit"))
      field([Acknowledgments], s("acknowledgements"))
    }
    refs()
    replay(table)
    if mode=="complete"{replay(image)}else{context if query(<gerona-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading[Figure legends];replay(image,legends:true)}}
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))) {
      if mode=="complete" { heading[Supplementary material]; supplements() }
      else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if has(s("graphical-abstract")) or has(s("graphical-abstract-text")) {
      if mode=="complete" { {show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}; s("graphical-abstract-text") }
      else { block(above:8pt)[Graphical abstract is supplied separately.] }
    }
    if named and has(s("cover-letter")) {if mode=="complete"{field([Cover letter],s("cover-letter"))}else{block(above:8pt)[The cover letter is supplied separately.]}}
  }
}
