#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "manuscript", "revision",)
  let authors = if named {g("authors",d:())} else {()}
  let title = g("title")
  let short-title = g("short_title")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(style:"italic",weight:"regular")
  show heading.where(level:5): set text(style:"italic",weight:"regular")
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let heading0(t) = heading(numbering:none,t)
  let section(t,k) = {
    if available(k) { heading0(t); s(k); parbreak() }
  }
  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let identity() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    if has(short-title) { block([Running title: #short-title]) }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      if aff.len()>0 {block(aff.join("; "))} else if has(a.at("affiliation",default:"")) {block(a.affiliation)}
      for k in ("address","email","orcid") { if has(a.at(k,default:"")) {block(a.at(k))} }
      if a.at("corresponding",default:false) {block([Corresponding author])}
    }
  }
  let private() = {
    section("Contact details","contact-details")
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Funding","funding")
    section("Conflict of interest","conflicts")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Data availability","data-availability")
    section("AI use declaration","ai-declaration")
  }
  let public-info() = {
    section("Ethics approval","ethics-blind")
    section("Data availability","data-availability-blind")
    section("Conflict of interest","conflicts-blind")
    section("AI use declaration","ai-declaration-blind")
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading0("References")
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
      } else { s("bib_manual") }
    }
  }
  let keywords() = {
    if meta.keywords_list.len()>0 { block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")]) }
  }
  let abstract() = {
    if available("abstract") or available("abstract-introduction") or available("abstract-methods") or available("abstract-results") or available("abstract-conclusions") {
      heading0("Abstract")
      set par(first-line-indent:0pt)
      if available("abstract") {s("abstract");parbreak()}
      if available("abstract-introduction") {block(width:100%,[#strong[Introduction:] #s("abstract-introduction")])}
      if available("abstract-methods") {block(width:100%,[#strong[Methods:] #s("abstract-methods")])}
      if available("abstract-results") {block(width:100%,[#strong[Results:] #s("abstract-results")])}
      if available("abstract-conclusions") {block(width:100%,[#strong[Conclusions:] #s("abstract-conclusions")])}
    }
    keywords()
  }
  let endnote-counter = counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry: it=>[]
  show footnote: it=>context {
    endnote-counter.step()
    context {
      let i=endnote-counter.get().first()
      [#metadata((index:i,body:it.body))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]
    }
  }
  let endnotes(include-manual:true) = context {
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or (include-manual and available("notes")) {
      heading0("Endnotes")
      for e in entries {
        block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])
      }
      if include-manual and available("notes") {s("notes")}
    }
  }
  let appendix() = context {
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let material=s("appendix")
    if not has(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
  }
  let supplement() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement")
    appendix()
  }
  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else if k==table{
        block(width:100%,below:6pt,sticky:true,align(center,[#if x.n!=none{[#x.supplement #x.n: ]}#x.title]))
        counter("export-table-note").update(0)
        {
          show footnote:n=>context{
            counter("export-table-note").step()
            context{
              let j=counter("export-table-note").get().first()
              pdf.artifact([#metadata((owner:i,index:j,body:n.body))<export-table-note>])
              super(str(j))
            }
          }
          x.body
        }
        context for n in query(<export-table-note>).map(m=>m.value).filter(n=>n.owner==i){
          block(width:100%,above:4pt,[#super(str(n.index)) #n.body])
        }
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title" {first-title();if named {identity();private()};endnotes(include-manual:false)}
  else if mode=="supplement" {supplement();endnotes(include-manual:false);if available("supplement") or available("appendix"){refs()}}
  else if mode=="figures" {first-title(t:[Figures]);artwork(image);endnotes(include-manual:false)}
  else if mode=="tables" {first-title(t:[Tables]);artwork(table);endnotes(include-manual:false)}
  else {
    first-title()
    if named {identity()}
    abstract()
    section("Practitioner Points","practitioner-points")
    s("body")
    public-info()
    if named {private()}
    endnotes()
    refs()
    if mode!="revision" {appendix()}
    if mode!="revision" {
      section("Additional figures","figures")
      section("Additional tables","tables")
    }
    if mode=="review-copy" {section("Supplementary material","supplement")}
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Supplement and appendices to view or export it.")}
  }
  if meta.at("document_part",default:"manuscript")=="revision" {
    if omitted-slot("appendix") {omission-notice("Appendix material is not included in this main export. Select Supplement and appendices to view or export it.")}
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export. Select Supplement and appendices to view or export it.")}
    if omitted-slot("figures") {omission-notice("The separate Figures section is not included in this main export. Select Separate figures to view or export them.")}
    if omitted-slot("tables") {omission-notice("The separate Tables section is not included in this main export. Select Separate tables to view or export them.")}
  }
}
