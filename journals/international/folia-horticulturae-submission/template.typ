#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8pt,spacing:14pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:19pt,below:8pt,sticky:true)
  show heading.where(level:1): h=>upper(h)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"bold")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  set table(align:(x,y)=>if x==0 {left+horizon}else{center+horizon},inset:4pt)
  show table.cell: set text(size:11pt,weight:"regular")
  show table.cell: set strong(delta:0)
  show table.cell: set par(leading:1.65pt,spacing:1.65pt)
  show figure.caption: set text(size:10pt)
  let table-mark(n) = {
    let notes=query(footnote.entry).map(e=>e.note)
    let own=notes.position(it=>it.numbering==table-mark and counter(footnote).at(it.location()).first()==n)
    let k=if own==none {1}else{notes.slice(0,own+1).filter(it=>it.numbering==table-mark).len()}
    range(k).map(_=>"*").join("")
  }
  show table: set footnote(numbering:table-mark)
  set footnote.entry(separator:[]) if mode=="Figures"
  show footnote.entry: e=>context {
    if mode!="Figures" or not query(<az-source-note>).any(m=>m.value==e.note.location()) {e}
  }
  set math.equation(numbering:"(1)")
  let pair(label,content)=if has(content) {block(width:100%,[*#label:* #content])}
  let field(label,content)=if has(content) {heading(numbering:none,label);content}
  let author-info()=if named and au.len()>0 {
    block(width:100%,strong(au.map(a=>a.name).join(", ")))
    for a in au {
      block(width:100%,[#{a.name} #a.at("affiliation",default:"")])
      pair("E-mail",a.at("email",default:""))
      if has(a.at("orcid",default:"")) {
        let oid=if a.orcid.starts-with("http") {a.orcid}else{"https://orcid.org/"+a.orcid}
        pair("ORCID",link(oid,oid))
      }
    }
    s("author-note")
  }
  let flow()={
    field("Introduction",s("introduction"))
    s("body")
    field("Conclusions",s("conclusion"))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    s("tables")
    s("figures")
  }
  let funding()=if has(s("funding")) {s("funding")} else if meta.at("funding_status",default:"Unspecified")=="None" {[No funding was received.]}
  let conflict()=if has(s("competing-interests")) {s("competing-interests")} else if meta.at("conflict_status",default:"Unspecified")=="None" {[The authors declare no conflict of interest.]}
  let references()=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
    heading(numbering:none)[References]
    let manual=slots.at("bib_manual",default:none)
    if has(manual) {manual}
    let entries=slots.at("bib_entries",default:())
    oni-bib-default(mode:"hanging",entries:entries,leading:8pt,entry-spacing:8pt)
  }
  let capture(content, prompt: true) = {
    show figure: f => context {
      if f.kind in (table,image) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr = if f.numbering == none { none } else { numbering(f.numbering,n) }
        pdf.artifact([#metadata((kind:f.kind,nr:nr,
          body:if p==none {f.body}else{p.body},
          title:if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title},
          translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note}))<az-object>])
        if prompt {
          block(above:6pt,below:6pt, [#if f.kind == table { [Insert Table] } else { [Insert Figure] } #nr here — #if f.kind==table or mode=="Complete" { [see end of manuscript.] } else { [supplied separately.] }])
        }
      } else if prompt { f }
    }
    show table: t => pdf.artifact([
      #metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<az-object>
      #if prompt {
        block(above:6pt,below:6pt,[Unnumbered table — [see end of manuscript.]])
      }
    ])
    if prompt { content } else {
      show selector(text).or(raw).or(quote): none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<az-source-note>]) }
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(content)
    }
  }
  if mode=="Cover letter" {
    block(width:100%,strong(meta.title))
    author-info()
    field("Cover letter",s("cover-letter"))
  } else if mode=="Graphical abstract" {
    block(width:100%,strong[Graphical abstract])
    s("graphical-abstract")
  } else if mode=="Highlights" {
    block(width:100%,strong[Highlights])
    s("highlights")
  } else {
    if mode not in ("Figures","Tables and figures") {
      if has(meta.at("running_title",default:"")) {pair("Running title",meta.running_title)}
      block(width:100%,text(size:11pt,weight:"bold",meta.title))
      author-info()
      pair("Abstract",s("abstract"))
      if meta.keywords_list.len()>0 {pair("Keywords",meta.keywords_list.sorted().join(", "))}
      field("Abbreviations",s("abbreviations"))
      capture(flow())
      if named {
        field("Acknowledgements",s("acknowledgements"))
        field("Funding",funding())
        field("Author contributions",s("author-contributions"))
        if has(s("cover-letter")) {block(above:6pt)[The cover letter is supplied separately.]}
      }
      field("Ethical approval",s("ethics-statement"))
      field("AI declaration",s("ai-declaration"))
      field("Conflict of interest",conflict())
      
      references()
      if has(s("supplementary-material")) {heading(numbering:none)[SUPPLEMENTARY MATERIALS];counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);show figure.where(kind:table):set figure(supplement:[Supplementary Table]);show figure.where(kind:image):set figure(supplement:[Supplementary Figure]);s("supplementary-material")}
    } else {
      block(width:100%,strong(meta.title))
      capture(flow(),prompt:false)
    }
    context {
      let objects=query(<az-object>).map(x=>x.value)
      let all=if mode=="Manuscript" {objects.filter(p=>p.kind==table)+objects.filter(p=>p.kind!=table)} else {objects}
      let started=false
      for p in all {
        let cap=if p.nr!=none or p.title!=none { [#if p.nr!=none {if p.kind==table {[Table]}else{[Figure]};[ #p.nr.]} #if p.title!=none {p.title}] }else{none}
        if mode=="Complete" or (mode=="Manuscript" and p.kind==table) or (mode=="Figures" and p.kind==image) {
          if started or mode not in ("Figures","Tables and figures") {pagebreak(weak:true)}
          started=true
          figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)
          if p.note!=none {p.note}
          if p.translated!=none {p.translated}
        }
      }
    }
    field("Figure legends",s("figure-legends"))
  }
}
