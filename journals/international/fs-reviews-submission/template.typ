#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let s(k) = slots.at(k, default: none)
  let g(k) = meta.at(k, default: "")
  let has(v) = v not in (none, "", [], [ ], ())
  let mode = meta.at("document_part", default: "complete")
  let kind = meta.at("article_type", default: "narrative")
  let label = (narrative: "Narrative Review", systematic-meta: "Systematic Review with Meta-analysis", systematic-no-meta: "Systematic Review without Meta-analysis").at(kind, default: "Review")
  let lead = 15.6pt
  let affiliations(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let field(label, value) = if has(value) {
    [#strong(label) #value]
    parbreak()
  }
  let section(label, value) = if has(value) {
    heading(numbering: none, label)
    value
    parbreak()
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set par.line(numbering: if mode in ("main", "complete") { n => text(size: 8pt, str(n)) } else { none }, numbering-scope: "document")
  show figure: set par.line(numbering: none)
  show table: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set footnote.entry(separator:none) if mode=="tables"
  set heading(numbering: none)
  show heading: set text(weight: "bold", size: 12pt)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading: set block(above: 20pt, below: lead, sticky: true)
  let title() = block(width: 100%, sticky: true, text(weight: "bold", meta.title))
  let letters(n) = numbering("a", n)
  let title-page() = {
    title()
    field([Article type:], label)
    field([Running title:], g("short_title"))
    if named {
      let degrees = g("author_degrees").split(";")
      for (i, a) in authors.enumerate() {
        let ids = affiliations(a).map(u => letters(units.position(x => x == u)+1))
        [#a.name#if ids.len()>0{super(ids.join(","))}#if has(degrees.at(i, default:"")){[, #degrees.at(i)]}]
        parbreak()
        if has(a.at("orcid",default:"")) {field([ORCID:],a.orcid)}
        if has(a.at("present_address",default:"")) {field([Present address:],a.present_address)}
        if has(a.at("address",default:"")) {field([Address:],a.address)}
        if has(a.at("email",default:"")) {field([Email:],a.email)}
      }
      for (i, u) in units.enumerate() { [#super(letters(i+1)) #u]; parbreak() }
      let corr = authors.filter(a => a.at("corresponding", default: false))
      if corr.len()==0 {
        let first = authors.find(a => has(a.at("email", default:"")))
        if first!=none {corr=(first,)}
      }
      for a in corr { field([Corresponding author:],a.name) }
      field([Correspondence:],g("correspondence_address"))
      section([Funding],s("funding"))
      section([Conflict of interest],s("competing-interests"))
      section([CRediT author contributions],s("author-contributions"))
      if kind!="narrative" {field([Reporting checklist statement:],g("prisma_attestation"))}
    }
    field([Text word count:],g("word_count"))
    field([Abstract word count:],g("abstract_word_count"))
  }
  let values(keys) = keys.map(s).filter(has).join([ ])
  let abs-all = ("abstract-importance","abstract-objective","abstract-data-sources","abstract-study-selection","abstract-main-outcomes","abstract-results","abstract-evidence-review","abstract-findings","abstract-conclusion")
  let abstract() = if has(s("abstract")) or abs-all.any(k=>has(s(k))) {
    heading(numbering:none)[Abstract]
    if kind=="narrative" {
      values(("abstract",)+abs-all)
      parbreak()
    } else {
      if has(s("abstract")) {s("abstract");parbreak()}
      let fields=if kind=="systematic-meta" {
        (([Importance:],("abstract-importance",)),([Objective:],("abstract-objective",)),([Data Sources:],("abstract-data-sources","abstract-evidence-review")),([Study Selection and Synthesis:],("abstract-study-selection",)),([Main Outcomes:],("abstract-main-outcomes",)),([Results:],("abstract-results","abstract-findings")),([Conclusion and Relevance:],("abstract-conclusion",)))
      }else{
        (([Importance:],("abstract-importance",)),([Objective:],("abstract-objective",)),([Evidence Review:],("abstract-evidence-review","abstract-data-sources","abstract-study-selection","abstract-main-outcomes")),([Findings:],("abstract-findings","abstract-results")),([Conclusion and Relevance:],("abstract-conclusion",)))
      }
      for (l, keys) in fields {field(l,values(keys))}
    }
  }
  let note-mark(n)=numbering("a",n)
  let art-number(f)=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
  let capture(content, source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none {
        pdf.artifact([#metadata((kind:f.kind,n:art-number(f),label:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<fs-art>])
        if not source-only {
          block(width:100%,above:6pt,below:6pt,[#f.supplement #art-number(f) is submitted separately.])
        }
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,label:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<fs-art>])
      if not source-only {block([Table is submitted separately.])}
    }
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<fs-source-note>])}
      pdf.artifact(content)
    } else {content}
  }
  show footnote.entry:e=>context if not query(<fs-table-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("tables","figures","captions") or not query(<fs-source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<fs-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if mode in ("tables","figures") and i>0 and not legend {pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.label #p.n.* #p.title])}
      if kind==table {
        cap
        if not legend {
          counter("fs-table-notes").update(0)
          context{
            {show footnote:f=>{
              counter("fs-table-notes").step()
              context{
                let mark=note-mark(counter("fs-table-notes").get().first())
                [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<fs-table-note>]
              }
            };p.body}
            if p.note!=none{block(p.note)}
            context for item in query(<fs-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
          }
        }
      } else {
        if not legend{align(center,p.body)}
        cap
      }
      if p.translated!=none {block(p.translated)}
      if kind!=table and p.note!=none {block(p.note)}
      p.footnotes
    }
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  let appendix(doc)={
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    let nodes=doc.at("children",default:(doc,))
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    let part(items,letter)={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>letter+str(n))
      items
    }
    if starts.len()==0 {
      heading(numbering:none)[Appendix A]
      counter(heading).update((1,))
      part(doc,"A")
    }else{
      for (i,start) in starts.enumerate(){
        let stop=starts.at(i+1,default:nodes.len())
        nodes.at(start)
        let prefix=if i==0{nodes.slice(0,start)}else{()}
        part((prefix+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
      }
    }
  }
  let manuscript()={
    s("body")
    s("figures")
    s("tables")
    if has(s("appendix")){appendix(s("appendix"))}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let declarations()={
    if named{section([Acknowledgments],s("acknowledgements"))}
    let ai=if named{s("ai-disclosure")}else{s("ai-disclosure-blind")}
    if has(ai){section([Declaration of generative AI use],ai)}
    else if g("ai_status")=="none"{section([Declaration of generative AI use],[The author(s) did not use generative AI in preparing this manuscript.])}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{if named{title();section([Cover letter],s("cover-letter"))}}
  else if mode=="supplement"{title();section([Supplementary material],s("supplementary"));refs()}
  else if mode in ("figures","tables","captions"){
    capture(manuscript(),source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="captions")
    if mode in ("figures","captions"){section([Figure captions],s("figure-legends"))}
  }else{
    if named{title-page();pagebreak(weak:true)}else{title()}
    abstract()
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    section([Essential points],s("essential-points"))
    if mode=="complete"{manuscript()}else{capture(manuscript())}
    declarations()
    refs()
    if mode=="complete"{
      section([Figure captions],s("figure-legends"))
      section([Supplementary material],s("supplementary"))
      if named{section([Cover letter],s("cover-letter"))}
    }else{
      if has(s("figure-legends")){[Figure captions are supplied separately.];parbreak()}
      if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
      if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
    }
  }
}
