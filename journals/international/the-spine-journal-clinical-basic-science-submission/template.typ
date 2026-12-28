#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let selected-file=meta.at("document_mode",default:"manuscript")
  let mode=selected-file
  let main=mode=="manuscript"
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors=if named {meta.authors} else {()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead=if meta.at("line_spacing",default:"double")=="one-half" {8.7pt} else {15.6pt}
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead+3pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"page") if main and meta.at("line_numbers",default:true)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt)
  let field(label,value,level:1)={
    if has(value) { heading(level:level,numbering:none,label); value; parbreak() }
  }
  let pair(label,value)={
    if has(value) { [*#label:* #value];parbreak() }
  }
  let title-top()={
    if has(meta.title) { block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title)) }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else { s("bib_manual") }
    }
  }
  let abstract-labs=((("abstract-background",),[Background Context]),(("abstract-objective",),[Purpose]),(("abstract-design",),[Study Design]),(("abstract-patient-sample",),[Patient Sample]),(("abstract-outcome-measures",),[Outcome Measures]),(("abstract-methods",),[Methods]),(("abstract-results",),[Results]),(("abstract-conclusion","abstract-conclusions",),[Conclusions]),(("abstract-clinical-significance",),[Clinical Significance]),)
  let abs-present=has(s("abstract")) or abstract-labs.any(x=>x.first().any(k=>has(s(k))))
  let abstract-block()={
    
    if abs-present {
      heading[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (keys,label) in abstract-labs {
        let values=keys.filter(k=>has(s(k))).map(s)
        let clinical=meta.at("study_type",default:"clinical")=="clinical"
        let appropriate=if clinical {label!=[Clinical Significance]} else {label not in ([Patient Sample],[Outcome Measures])}
        if values.len()>0 {
          if appropriate or complete {pair(label,values.join([ ]))}
          else {block(above:5pt)[The selected study type does not use this abstract field. Choose Complete review copy to view it: #label.]}
        }
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let title-page()={
    
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) {[, #degree]}#if units(a).len()>0 {super(units(a).map(u=>numbering("a",affiliations.position(v=>v==u)+1)).join(","))}]
        parbreak()
      }
      for (i,u) in affiliations.enumerate() { [#super(numbering("a",i+1)) #u];parbreak() }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {contacts=authors.filter(a=>has(a.at("email",default:"")))}
      for a in contacts {
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
        pair([Postal address],meta.at("correspondence_address",default:""))
        pair([Telephone],meta.at("correspondence_phone",default:""))
        
      }
      for (label,key) in (([Running title],"running_title"),([Text word count],"word_count"),([Abstract word count],"abstract_word_count"),) {pair(label,meta.at(key,default:""))}
      for (label,key) in (([Funding],"funding"),([Competing interests],"competing-interests"),([Conflict of interest],"conflict-of-interest"),([Acknowledgments],"acknowledgements"),([Ethics approval],"ethics"),([Consent],"consent"),([Data availability],"data-availability"),([Author contributions],"author-contributions"),([CRediT],"credit"),) {field(label,s(key))}
      
    }
  }
  let print-body()={
    
    field([Introduction],s("introduction"))
    let method-notes()={
      if not named {pair([Ethical approval],s("anonymous-ethics"));pair([Informed consent],s("anonymous-consent"))}
    }
    let doc=s("body")
    let items=if has(doc) {doc.at("children",default:(doc,))} else {()}
    let is-method(el)=el.func()==heading and el.at("body",default:none) in ([Methods],[METHODS],[Materials and Methods],[Materials and methods])
    if has(s("methods")) {heading[Materials and Methods];method-notes();s("methods");parbreak()}
    if items.any(is-method) and not has(s("methods")) {
      let first=items.position(is-method)
      items.slice(0,first+1).join()
      method-notes()
      items.slice(first+1).join()
      parbreak()
    } else {
      if not has(s("methods")) {method-notes()}
      if has(doc) {doc;parbreak()}
    }
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Limitations],s("limitations"),level:2)
    field([Clinical relevance],s("clinical-relevance"),level:2)
    field([Conclusion],s("conclusions"))
    field([AI disclosure],s("ai-disclosure"))
    if not named {field([Data availability],s("anonymous-data-availability"))}
  }
  let appendix() = context {
    let material=s("appendix")
    if not has(material) { return }
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let items=material.at("children",default:(material,))
    let index=0
    if not items.any(it=>it.func()==heading and it.depth==1) { heading[Additional details] }
    for item in items {
      if item.func()==heading and item.depth==1 {
        index+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        item
      } else {
        let arm=calc.max(index,1)
        set figure(numbering:n=>numbering("A.1",arm,n))
        set math.equation(numbering:n=>[(#numbering("A.1",arm,n))])
        item
      }
    }
    for (ctr,number) in saved {ctr.update(number)}
  }
  let supplements() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let has-supp=("supplementary","supplementary-references").any(k=>has(s(k)))
  if mode=="cover" {title-page();field([Cover letter],s("cover-letter"))}
  else if mode=="title-page" {title-page()}
  else if mode=="supplement" {heading[Supplementary material];supplements();refs()}
  else if mode=="artwork" {
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
        let p=oni-parts(f)
        let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note})
        pdf.artifact([#metadata(item)<artwork-proof>])
      }
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none))<artwork-proof>])
      pdf.artifact({
        print-body()
        s("tables")
        s("figures")
        appendix()
      })
    }
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    context for (i,x) in query(<artwork-proof>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,below:5pt)[#if has(x.supplement) {x.supplement;[ ]}#if has(x.num) {x.num;[. ]}#x.title]}
      if x.kind==table {caption;x.body}else{align(center,x.body);caption}
      if has(x.translated) {x.translated}
      if has(x.note) {x.note}
    }
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
  }
  
  else {
    if complete {title-page();pagebreak(weak:true)}
    if named and not complete {title-page()} else {title-top()}
    abstract-block()
    
    if abs-present and ("body","introduction","methods","results","discussion").any(k=>has(s(k))) {pagebreak(weak:true)}
    print-body()
        for k in ("tables","figures","figure-legends") {if has(s(k)) {s(k);parbreak()}}
    appendix()
    refs()

    if has-supp {
      if complete {heading[Supplementary material];supplements()}
      else {block(above:8pt)[Submit supplementary material separately. Choose Export mode → Supplementary material.]}
    }
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[Choose Export mode → Cover letter to generate the separate submission letter.]}
    }
  }
}
