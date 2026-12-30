#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let locale-notice(en,zh,tw)=if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{zh}else{en}
  show: oni-academic-defaults
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure") {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let designated=authors.filter(a=>a.at("corresponding",default:false))
  let contacts=if designated.len()>0{designated}else{authors.filter(a=>filled(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>filled(a.at("email",default:""))).len()))}
  let part(k, title, titled: true) = if has(k) {
    let nodes = slot(k).fields().at("children", default: (slot(k),))
    if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
      if k.starts-with("abstract-") {block(sticky:true,strong(title))} else {heading(numbering: none, title)}
    }
    slot(k)
    parbreak()
  }
  let field(k,label)=if filled(get(k)){block(width:100%,[#strong(label) #get(k)])}
  let lead = 15.6pt
  let space = 15.6pt
  set document(title: meta.title, author: if mode in ("manuscript","review-copy","title-page"){authors.map(a=>a.name)}else{()})
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent:(amount:.5in,all:true), leading: lead, spacing:space, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: space + 6pt, below: lead, sticky: true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading:set par(first-line-indent:0pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(leading: lead, spacing: lead)
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above: space, below: space)
  set table(align: left + top, inset: (x: 4pt, y: 7.8pt))
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line()=if filled(meta.title){block(width:100%,below:12pt,sticky:authors.len()>0,align(center,text(size:12pt,weight:"bold",meta.title)))}
  let author-line() = if authors.len() > 0 {
    block(width: 100%, below: 8pt, {
      for (i, a) in authors.enumerate() {
        if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
        a.name
        let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
        if markers.len() > 0 {super(markers.join(","))}
        if a in contacts {super("*")}
        if filled(a.at("note",default:"")) or filled(a.at("present_address",default:"")){footnote([#a.at("note",default:"")#if filled(a.at("present_address",default:"")){[ Present address: #a.present_address]}])}
      }
    })
    for (i,u) in all-units.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in authors.filter(a=>filled(a.at("address",default:"")) and a not in contacts and a.address not in units(a)){block(width:100%,[#a.name: #a.address])}
    for a in contacts {
      [*Corresponding author:* #a.name]
      let e = a.at("email", default: "")
      if filled(e){[, #link("mailto:" + e, e)]}
      if filled(a.at("address",default:"")){[, #a.address]}
      parbreak()
    }
  }
  let refs-list()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{slot("bib_manual")}
  }
  let source-art(content, inline-cues:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if inline-cues{
          if f.kind==table{block(width:100%,emph([#f.supplement #n is supplied separately.]))}
          else{block(width:100%,emph([#f.supplement #n is supplied separately.]))}
        }
      }
    }
    show table:t=>{
      pdf.artifact({
        [#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]
        if inline-cues{emph(locale-notice("Table supplied separately.","表格另行提交。","表格另行提交。"))}
      })
    }
    if inline-cues{content}else{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      show footnote.entry: _=>none
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(7pt,weak:true)}
    table-body(p.body)
    if not p.above{v(7pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let separate-art(kind, legends:false)=context {
    for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let appendix() = {
      if has("appendix") {
        let ap=slot("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:space,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let abstracts()={
    let items=(("abstract-background","Background"),("abstract-purpose","Purpose"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
    if has("abstract") or items.any(x=>has(x.first())){
      heading(numbering:none)[Abstract]
      for (k,label) in items{if has(k){block(width:100%,[#strong(label): #slot(k)])}}
      slot("abstract")
    }
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let author-details()=if named{
    title-line()
    author-line()
    field("correspondence_address","Correspondence address:")
    field("word_count","Word count:")
    for (k,label) in (("correspondence","Correspondence"),("author-details","Author details"),("acknowledgements","Acknowledgements"),("author-contributions","Author contributions"),("funding","Funding"),("competing-interests","Conflicts of interest"),("irb-statement","Institutional review board approval"),("submission-declaration","Submission declaration")){part(k,label)}
  }
  if mode=="title-page"{author-details()}
  else if mode=="figures-file" or mode=="tables-file" or mode=="legends-file" {
    set footnote.entry(separator:none)
    source-art(("body","tables","figures").map(k=>slots.at(k,default:[])).join())
    if mode=="legends-file"{part("figure-legends","Figure legends")}
    separate-art(if mode=="tables-file"{table}else{image},legends:mode=="legends-file")
  }else if mode=="appendices"{appendix()}
  else if mode=="supplement"{part("supporting-information","Supporting information");refs-list()}
  else if mode=="highlights"{part("highlights","Highlights")}
  else{
    title-line()
    if named{author-line()}
    abstracts()
    if mode=="manuscript"{
      source-art({if has("body"){oni-run-in-headings(slot("body"),levels:(4,5))};slot("tables");slot("figures")},inline-cues:true)
    }else{
      if has("body"){oni-run-in-headings(slot("body"),levels:(4,5))}
      part("tables","Tables")
      part("figures","Figures")
    }
    for (k,label) in (("data-availability","Data Availability Statement"),("ai-disclosure","Disclosure of AI Use")){part(k,label)}
    refs-list()
    if mode=="manuscript"{
      part("figure-legends","Figure Legends")
      if has("appendix"){block(width:100%,emph(locale-notice("Appendices are supplied separately.","附录另行提交。","附錄另行提交。")))}
      if has("supporting-information"){block(width:100%,emph([Supporting information is supplied separately.]))}
      if has("highlights"){block(width:100%,emph([Highlights are supplied separately.]))}
    }else{
      if has("appendix"){pagebreak(weak:true);appendix()}
      part("figure-legends","Figure legends")
      part("supporting-information","Supporting information")
      part("highlights","Highlights")
      if named{pagebreak(weak:true);author-details()}
    }
  }
}
