#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let result = slots
    result.insert("data-availability",result.at("data-availability-blind",default:none))
    result
  } else { slots }
  let appendix-notice = if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant") { "補充材料需另行提交。" } else if meta.at("lang_code",default:"en")=="zh" { "补充材料需另交。" } else { "Supplementary material: Submit this separately." }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ],"")
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k,title,allow:true)=if allow and has(k){
    let content=slot(k)
    if not content.at("children",default:(content,)).any(e=>e.func()==heading and e.at("depth",default:0)==1){heading(numbering:none,title)}
    content;parbreak()
  }
  let field(k,title)=if get(k,default:"") not in ("",none,[]){[#strong(title) #get(k)];parbreak()}
  set document(title:if meta.title=="" { "Untitled manuscript" } else { meta.title },author:authors.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  let er=get("journal_profile",default:"common")=="embo-reports"
  let ej=get("journal_profile",default:"common")=="embo-journal" or er
  let note(msg)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",msg))
  let cap-art(c,ev:false,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,ev:ev,n:n,supp:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<embo-art>])
      if not source-only{note(if f.kind==image{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n follows the figure legends.]})}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,ev:ev,n:none,supp:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<embo-art>#if not source-only{note([Table follows the figure legends.])}])
    show image:i=>pdf.artifact([#metadata((kind:image,ev:ev,n:none,supp:[Figure],body:i,title:none,note:none,translated:none,footnotes:none))<embo-art>#if not source-only{note([Image supplied separately.])}])
    if source-only{
      show selector(text).or(heading,list,enum,math.equation,ref,raw,quote,parbreak,pagebreak):none
      show footnote:none
      pdf.artifact(c)
    }else{c}
  }
  let art-list(kind,ev:false,legend-only:false,body-only:false)=context{
    let rows=query(<embo-art>).map(x=>x.value).filter(r=>r.kind==kind and r.ev==ev)
    for r in rows{
      if r.n!=none or (r.title!=none and not body-only){block(width:100%,sticky:not legend-only,[#strong[#r.supp #r.n.] #if not body-only{r.title}])}
      if not legend-only{r.body}
      if not body-only{for v in (r.translated,r.note,r.footnotes){if v!=none{v}}}
      if not legend-only{parbreak()}
    }
  }
  let ev-content(source-only:false)=if has("ev-figures"){
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"EV1")
    cap-art(slot("ev-figures"),ev:true,source-only:source-only)
  }
  let appendix-body()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(heading).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Appendix Figure])
    show figure.where(kind:table):set figure(supplement:[Appendix Table])
    set math.equation(numbering:"(S1)")
    set heading(numbering:"A.1",supplement:[Appendix])
    block(width:100%,text(size:14pt,weight:"bold",[Appendix for #meta.title]))
    [#metadata(none)<embo-appendix-start>]
    outline(title:[Contents],target:selector(figure).after(<embo-appendix-start>).before(<embo-appendix-end>))
    if has("appendix"){pagebreak(weak:true);slot("appendix")}
    [#metadata(none)<embo-appendix-end>]
  }
  let appendix-location()=if has("appendix"){
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Appendix Figure])
    show figure.where(kind:table):set figure(supplement:[Appendix Table])
    show selector(figure).or(table,image,text,heading,list,enum,math.equation,ref,raw,quote,footnote,parbreak,pagebreak):none
    pdf.artifact(slot("appendix"))
  }
  let structured-body()={
    let order=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("methods",[Methods]))
    let keys=order.map(x=>x.first())
    let groups=()
    let gr=(head:none,items:())
    if has("body"){
      let c=slot("body")
      for e in c.at("children",default:(c,)){
        if e.func()==heading and e.at("depth",default:1)==1{if gr.head!=none or gr.items.len()>0{groups.push(gr)};gr=(head:e,items:())}
        else{gr.items.push(e)}
      }
      if gr.head!=none or gr.items.len()>0{groups.push(gr)}
    }
    let grouped=(lead:())
    let current="lead"
    for item in groups{
      let raw=if item.head==none{""}else{lower(number-text(item.head.body))}
      let k=if raw in ("materials and methods","materials & methods","methodology"){"methods"}else if raw in ("results and discussion","results & discussion"){"results"}else{raw}
      if k in keys{current=k}
      grouped.insert(current,grouped.at(current,default:())+(item,))
    }
    for r in grouped.lead{r.head;cap-art(r.items.join())}
    for (k,label) in order{
      let rows=grouped.at(k,default:())
      if has(k) or rows.len()>0 or (k=="methods" and (has("reagents-tools") or has("methods-protocols"))){
        heading(numbering:none,if k=="results" and rows.any(x=>x.head!=none and lower(number-text(x.head.body)).contains("results and discussion")){[Results and Discussion]}else{label})
        if k=="methods"{if has("reagents-tools"){if er and mode=="manuscript"{note([Reagents and Tools Table is supplied separately.])}else{heading(level:2,numbering:none)[Reagents and tools table];slot("reagents-tools");parbreak()}}}
        if has(k){cap-art(slot(k));parbreak()}
        for (i,r) in rows.enumerate(){if i>0 and r.head!=none{r.head};cap-art(r.items.join());parbreak()}
        if k=="methods" and has("methods-protocols"){heading(level:2,numbering:none)[Methods and Protocols];cap-art(slot("methods-protocols"))}
      }
    }
    cap-art(slot("tables"));cap-art(slot("figures"))
  }
  let synopsis()={
    part("synopsis-blurb","Synopsis")
    part("synopsis-points","Key results")
    if has("synopsis-image"){slot("synopsis-image")}
    part("impact","Impact")
  }
  let ej-body()={
    if has("abstract"){heading(numbering:none)[Abstract];cap-art(slot("abstract"));parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")]);parbreak()}
    structured-body()
    heading(numbering:none)[Data Availability]
    if has("data-availability"){slot("data-availability")}
    part(if named{"ai-declaration"}else{"ai-declaration-blind"},"Declaration of generative AI and AI-assisted technologies in the writing process")
    if named and (has("acknowledgements") or has("funding")){heading(numbering:none)[Acknowledgements];slot("acknowledgements");parbreak();if has("funding"){[Funding: #slot("funding")];parbreak()}}
    heading(numbering:none)[Disclosure and Competing Interests Statement]
    if has(if named{"competing-interests"}else{"competing-interests-blind"}){slot(if named{"competing-interests"}else{"competing-interests-blind"})}
    if has("bibliography"){heading(numbering:none)[References];render-bib(slot("bibliography"),size:12pt,leading:15.6pt,entry-spacing:16pt)}
    else if has("bib_manual"){heading(numbering:none)[References];slot("bib_manual")}
    context if query(<embo-art>).any(x=>x.value.kind==image and not x.value.ev) or has("figure-legends"){heading(numbering:none)[Figure Legends];art-list(image,legend-only:true);slot("figure-legends")}
    art-list(table)
    ev-content(source-only:true)
    if has("ev-figures") or has("ev-figure-legends"){heading(numbering:none)[Expanded View Figure Legends];art-list(image,ev:true,legend-only:true);slot("ev-figure-legends")}
    if mode=="review-copy"{
      art-list(image,body-only:true);art-list(image,ev:true,body-only:true);art-list(table,ev:true)
      if has("appendix"){pagebreak(weak:true);appendix-body()}
      synopsis()
      part("author-contributions","Author Contributions for submission system",allow:named)
      part("response-to-reviewers","Response to reviewers",allow:named)
    }else{
      if has("appendix"){appendix-location();note([Appendix supplied as a separate PDF.])}
      if has("synopsis-blurb") or has("synopsis-points") or has("synopsis-image") or has("impact"){note([Synopsis is supplied separately.])}
      if named and has("author-contributions"){note([Author contribution information is supplied separately.])}
      if named and has("response-to-reviewers"){note([Response to reviewers is supplied separately.])}
    }
  }
  if mode=="artwork" {
    set footnote.entry(separator:none)
    show footnote.entry:none
    cap-art({slot("abstract");slot("introduction");slot("results");slot("body");slot("discussion");slot("methods");slot("methods-protocols");slot("figures")},source-only:true)
    art-list(image,body-only:true)
    ev-content(source-only:true);art-list(image,ev:true,body-only:true);art-list(table,ev:true)
  } else if mode=="reagents"{part("reagents-tools","Reagents and Tools Table")}
  else if mode=="synopsis"{synopsis()}
  else if mode=="contributions"{if named{part("author-contributions","Author Contributions for submission system")}}
  else if mode=="response"{if named{part("response-to-reviewers","Response to reviewers")}}
  else if mode == "supplement" and ej{appendix-body()}
  else if mode == "tables-file" {
    part("tables","Tables")
  } else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    part("appendix","Supplementary material")
  } else {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,authors.enumerate().map(((i,a))=>{
          a.name
          let deg=degrees.at(i,default:"")
          if deg!=""{[, #deg]}
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0{super(marks.join(","))}
          if a.at("corresponding",default:false){super("*")}
        }).join([, ]))
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        if ej{for a in authors{for (k,l) in (("orcid","ORCID"),("present_address","Present address")){if a.at(k,default:"") not in ("",none){block([#a.name — #l: #a.at(k)])}}}}
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        field("short_title",[Short title:])
        field("word_count",[Text word count:])
        field("abstract_word_count",[Abstract word count:])
      }
    }
  if ej{ej-body()}else{
  if has("abstract") {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    heading(numbering:none)[Abstract]
    slot("abstract");parbreak()
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  part("impact","Impact")
  part("introduction","Introduction")
  part("results","Results")
  if has("body") { slot("body"); parbreak() }
  part("discussion","Discussion")
  part("methods","Methods")
  part("reagents-tools","Reagents and Tools Table")
  part("methods-protocols","Methods and Protocols")
  part("data-availability","Availability of data and materials")
  part(if named{"ai-declaration"}else{"ai-declaration-blind"},"AI declaration")
  part("acknowledgements","Acknowledgments",allow:named)
  part("author-contributions","Author contributions",allow:named)
  part("funding","Funding",allow:named)
  part("competing-interests","Competing interests",allow:named)
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  part("tables","Tables")
  part("figure-legends","Figure legends")
  part("figures","Figures")
  if has("ev-figures"){part("ev-figures","Expanded View material")};part("ev-figure-legends","Expanded View Figure Legends")
  if not is-main{part("synopsis-blurb","Synopsis");part("synopsis-points","Key results");slot("synopsis-image");part("response-to-reviewers","Response to reviewers",allow:named)}
  else if has("synopsis-blurb") or has("synopsis-points") or has("synopsis-image"){note([Synopsis is supplied separately.])}
  if not is-main{part("appendix","Supplementary material")}else if has("appendix"){block(width:100%,above:6pt,below:6pt,text(style:"italic",appendix-notice))}
  }
  }
}
