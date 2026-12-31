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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:14.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set block(above:19pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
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
  set footnote.entry(separator:[]) if mode=="Tables and figures"
  show footnote.entry: e=>context {
    if mode!="Tables and figures" or not query(<az-source-note>).any(m=>m.value==e.note.location()) {e}
  }
  let references()=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
    text(size:12pt,weight:"bold",[References]);parbreak()
    let manual=slots.at("bib_manual",default:none)
    if has(manual) {manual}
    let langs=(pl:[Polish],hr:[Croatian],cs:[Czech],de:[German],es:[Spanish],pt:[Portuguese],fr:[French],zh:[Chinese],ja:[Japanese],ko:[Korean],ru:[Russian])
    let entries=slots.at("bib_entries",default:()).map(e=>{
      let lang=langs.at(e.lang,default:none)
      if lang==none {e} else {e+(body:[#e.body (in #lang)])}
    })
    oni-bib-default(mode:"hanging",entries:entries,leading:8.7pt,entry-spacing:8.7pt)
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
          block(above:6pt,below:6pt, [#if f.kind == table { [Insert Table] } else { [Insert Figure] } #nr here — #if mode == "Complete" { [see end of manuscript.] } else { [select Export part → Tables and figures.] }])
        }
      } else if prompt { f }
    }
    show table: t => pdf.artifact([
      #metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<az-object>
      #if prompt {
        block(above:6pt,below:6pt,[Unnumbered table — #if mode == "Complete" { [see end of manuscript.] } else { [select Export part → Tables and figures.] }])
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
      
      block(width:100%,text(size:13pt,weight:"bold",meta.title))
      author-info()
      pair("Abstract",s("abstract"))
      if meta.keywords_list.len()>0 {pair("Keywords",meta.keywords_list.join("; "))}
      
      capture(flow())
      if named {
        field("Acknowledgements",s("acknowledgements"))
        field("Funding",funding())
        field("Author contributions",s("author-contributions"))
        if has(s("cover-letter")) {block(above:6pt)[The cover letter is available from Export part → Cover letter.]}
      }
      field("Ethical approval",s("ethics-statement"))
      field("AI declaration",s("ai-declaration"))
      field("Conflict of interest",conflict())
      if has(s("highlights")) {block(above:6pt)[Highlights are available from Export part → Highlights.]}
      if has(s("graphical-abstract")) {block(above:6pt)[The graphical abstract is available from Export part → Graphical abstract.]}
      references()
      
    } else {
      block(width:100%,strong(meta.title))
      capture(flow(),prompt:false)
    }
    context {
      let all=query(<az-object>).map(x=>x.value)
      let started=false
      if mode=="Manuscript" and all.len()>0 {block(sticky:true,above:12pt,below:6pt,text(size:12pt,weight:"bold",[Table and figure legends]))}
      for p in all {
        let cap=if p.nr!=none or p.title!=none { [#if p.nr!=none {if p.kind==table {[Table]}else{[Fig.]};[ #p.nr.]} #if p.title!=none {p.title}] }else{none}
        if mode in ("Complete","Tables and figures") {
          if started or mode not in ("Figures","Tables and figures") {pagebreak(weak:true)}
          started=true
          figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)
          if p.note!=none {p.note}
          if p.translated!=none {p.translated}
        } else if mode=="Manuscript" {
          if cap!=none {block(width:100%,cap)}
          if p.note!=none {p.note}
        }
      }
    }
    field("Figure legends",s("figure-legends"))
  }
}
