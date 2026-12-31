#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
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
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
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
          else {block(above:5pt)[This abstract field does not apply to the selected study type. It is retained in the complete review copy: #label.]}
        }
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.join("; "))}
  }
  let title-page(full:true)={
    title-top()
    if named {
      let degrees=meta.at("author_degrees",default:"").split(";")
      for (i,a) in authors.enumerate() {
        let degree=degrees.at(i,default:"")
        [#a.name#if has(degree) {[, #degree]}#if units(a).len()>0 {super(units(a).map(u=>numbering("a",affiliations.position(v=>v==u)+1)).join(","))}#if has(a.at("note",default:"")){footnote(a.note)}#if has(a.at("present_address",default:"")){if has(a.at("note",default:"")){super(",")};footnote([Present address: #a.present_address])}]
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
      if full {for (label,key) in (([Running title],"running_title"),([Text word count],"word_count"),([Abstract word count],"abstract_word_count"),) {pair(label,meta.at(key,default:""))}
      for (label,key) in (([Funding],"funding"),([Competing interests],"competing-interests"),([Conflict of interest],"conflict-of-interest"),([Acknowledgments],"acknowledgements"),([Author contributions],"author-contributions"),([CRediT],"credit"),) {field(label,s(key))}}
    }
  }
  let print-body()={
    field([Introduction],s("introduction"))
    let method-notes()={
      if named {pair([Ethical approval],s("ethics"));pair([Informed consent],s("consent"))}else{pair([Ethical approval],s("anonymous-ethics"));pair([Informed consent],s("anonymous-consent"))}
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
    if named {field([Data availability],s("data-availability"))}else{field([Data availability],s("anonymous-data-availability"))}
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
  let source-art(content, main:false, tables:true) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied separately.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{table-body(oni-figure-layout(p))}
  })
  let emit-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  if mode=="cover" {title-page();field([Cover letter],s("cover-letter"))}
  else if mode=="title-page" {title-page()}
  else if mode=="supplement" {heading[Supplementary material];supplements();refs()}
  else if mode=="highlights"{field([Highlights],s("highlights"))}
  else if mode in ("artwork","figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art({print-body();s("tables");s("figures");appendix()})
    if mode in ("artwork","figures","captions"){emit-art(image,legends:mode=="captions")}
    if mode in ("artwork","tables"){if mode=="artwork"{pagebreak(weak:true)};emit-art(table)}
    if mode in ("artwork","captions"){field([Figure captions],s("figure-legends"))}
  }
  else {
    if complete {title-page(full:true);pagebreak(weak:true)}
    if named and not complete {title-page(full:true)} else {title-top()}
    abstract-block()
    if abs-present and ("body","introduction","methods","results","discussion").any(k=>has(s(k))) {pagebreak(weak:true)}
    if main{source-art({print-body();s("tables");s("figures");appendix()},main:true,tables:false)}else{print-body();s("tables");s("figures");appendix()}
    refs()
    if main{context {let images=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image);if images.len()>0 or has(s("figure-legends")){heading[Figure captions];emit-art(image,legends:true);s("figure-legends")}}}else{field([Figure captions],s("figure-legends"))}
    if has-supp {
      if complete {heading[Supplementary material];supplements()}
      else {block(above:8pt)[Supplementary material is supplied separately.]}
    }
    if has(s("highlights")){if complete{field([Highlights],s("highlights"))}else{block([Highlights are supplied separately.])}}
    if named and has(s("cover-letter")) {
      if complete {field([Cover letter],s("cover-letter"))}
      else {block(above:8pt)[The cover letter is supplied separately.]}
    }
  }
}
