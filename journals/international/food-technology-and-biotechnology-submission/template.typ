#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let au = if named { meta.authors } else { () }
  let mode = meta.at("export_part", default:"Manuscript")
  let kind = meta.at("article_type",default:"Original scientific paper")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8pt,spacing:14pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:11pt,weight:"regular")
  show heading: set block(above:18pt,below:8pt,sticky:true)
  show heading.where(level:1): h=>upper(h)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"normal")
  show heading.where(level:4): h=>[#h.body. ]
  show figure: set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set align(left)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"/1/")
  let pair(label,content) = if has(content) {block(width:100%,[*#label:* #content])}
  let field(label,content) = if has(content) {heading(numbering:none,label);content}
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let author-name(a) = {
    let w=a.name.split(" ")
    let given=a.at("given_name",default:if w.len()>1 {w.slice(0,-1).join(" ")} else {""})
    let family=a.at("family_name",default:w.last())
    if has(given) { [#given ] }
    underline(family)
  }
  let author-info() = if named and au.len()>0 {
    let contacts=au.filter(a=>a.at("corresponding",default:false))
    block(width:100%,align.with(right)({
      au.map(a=>{
        author-name(a)
        let n=affs.position(x=>x==a.at("affiliation",default:""))
        if n!=none and affs.len()>1 {super(str(n+1))}
        if a.at("corresponding",default:false) {
          if a==contacts.first() {
            set footnote(numbering:"*")
            footnote([*Corresponding author:* #contacts.map(c=>[ #c.name #c.at("email",default:"") #c.at("orcid",default:"")]).join("; ") #meta.at("correspondence_address",default:"") #s("author-note")])
          } else {super("*")}
        }
      }).join(", ")
    }))
    for (i,a) in affs.enumerate() {
      block(width:100%,align.with(right)(text(size:11pt,[#if affs.len()>1 {super(str(i+1))} #a])))
    }
    if contacts.len()>0 {counter(footnote).update(0)} else {s("author-note")}
  }
  let flow() = {
    field("Introduction",s("introduction"))
    oni-run-in-headings(s("body"), levels:(4,))
    field("Conclusions",s("conclusion"))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    s("tables")
    s("figures")
  }
  let references() = if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
    heading(numbering:none)[REFERENCES]
    let manual=slots.at("bib_manual",default:none)
    if has(manual) {manual}
    let langs=(pl:[Polish],hr:[Croatian],cs:[Czech],de:[German],es:[Spanish],pt:[Portuguese],fr:[French],zh:[Chinese],ja:[Japanese],ko:[Korean],ru:[Russian])
    let entries=slots.at("bib_entries",default:()).map(e=>{
      let lang=langs.at(e.lang,default:none)
      if lang==none {e} else {e+(body:[#e.body (in #lang)])}
    })
    oni-bib-default(mode:"grid",entries:entries,leading:8pt,entry-spacing:8.7pt)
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
          note:if p==none{none}else{p.note}))<ftb-object>])
        if prompt {
          block(above:6pt,below:6pt, [#if f.kind == table { [Insert Table] } else { [Insert Figure] } #nr here — #[see end of manuscript.]])
        }
      } else if prompt { f }
    }
    show table: t => pdf.artifact([
      #metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<ftb-object>
      #if prompt {
        block(above:6pt,below:6pt,[Unnumbered table — #[see end of manuscript.]])
      }
    ])
    if prompt { content } else {
      show selector(text).or(raw).or(quote): none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<ftb-source-note>]) }
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(content)
    }
  }
  let funding()=if has(s("funding")) {s("funding")} else if meta.at("funding_status",default:"Unspecified")=="None" {[No funding was received.]}
  let conflict()=if has(s("competing-interests")) {s("competing-interests")} else if meta.at("conflict_status",default:"Unspecified")=="None" {[The authors declare no conflict of interest.]}
  if mode=="Cover letter" {
    block(width:100%,strong(meta.title))
    author-info()
    field("AUTHORS' CONTRIBUTION",s("author-contributions"))
    field("COVER LETTER",s("cover-letter"))
    if named {v(20pt);line(length:55mm);[Corresponding author signature]}
  } else if mode=="Supplement" {
    block(width:100%,strong[SUPPLEMENTARY MATERIAL])
    show figure.where(kind:image):set figure(numbering:"S1",supplement:[Fig.])
    show figure.where(kind:table):set figure(numbering:"S1",supplement:[Table])
    set math.equation(numbering:"/S1/")
    s("supplementary-material")
    references()
  } else if mode=="Graphical abstract" {
    block(width:100%,strong[GRAPHICAL ABSTRACT])
    s("graphical-abstract")
  } else {
    block(width:100%,align(center,text(size:13pt,weight:"bold",meta.title)))
    if has(meta.at("running_title",default:"")) {block(width:100%,align(center,[Running head: #meta.running_title]))}
    author-info()
    if has(meta.at("preprint",default:"")) {footnote([Preprint: #meta.preprint])}
    let groups=(("Research background","abstract-introduction"),("Experimental approach","abstract-methods"),("Results and conclusions","abstract-results"),("Novelty and scientific contribution","abstract-conclusion"))
    if has(s("abstract")) or groups.any(g=>has(s(g.at(1)))) {
      heading(numbering:none)[SUMMARY]
      capture({
        s("abstract")
        for (label,key) in groups {
          if kind in ("Review","Minireview") {if has(s(key)) {s(key);parbreak()}}
          else if has(s(key)) {block(width:100%,[#emph(label). #s(key)])}
        }
      })
      parbreak()
    }
    if meta.keywords_list.len()>0 {pair("Keywords",meta.keywords_list.join("; "))}
    capture(flow())
    if named {
      if has(s("acknowledgements")) or has(s("ai-declaration")) {heading(numbering:none)[ACKNOWLEDGEMENTS];s("acknowledgements");parbreak();s("ai-declaration")}
      field("FUNDING",funding())
    }
    field("ETHICAL APPROVAL",s("ethics-statement"))
    field("CONFLICT OF INTEREST",conflict())
    if has(s("supplementary-material")) {
      heading(numbering:none)[SUPPLEMENTARY MATERIAL]
      [Supplementary materials are available from Export part → Supplement for separate online publication.]
    }
    if named {
      field("AUTHORS' CONTRIBUTION",s("author-contributions"))
      if au.any(a=>has(a.at("orcid",default:""))) {
        heading(numbering:none)[ORCID ID]
        for a in au.filter(a=>has(a.at("orcid",default:""))) {block(width:100%,[#{a.name} #a.orcid])}
      }
      if has(s("cover-letter")) {block(above:6pt)[The cover letter is available from Export part → Cover letter.]}
    }
    if has(s("graphical-abstract")) {block(above:6pt)[The graphical abstract is available from Export part → Graphical abstract.]}
    references()
    field("DATA AVAILABILITY STATEMENT",s("data-availability"))
    context {
      let all=query(<ftb-object>).map(x=>x.value)
      if all.len()>0 {
        pagebreak(weak:true)
        heading(numbering:none)[TABLE AND FIGURE SECTION]
        for p in all {
          let cap=if p.nr!=none or p.title!=none { [#if p.nr!=none {if p.kind==table {[Table]}else{[Fig.]};[ #p.nr.]} #if p.title!=none {p.title}] }else{none}
          figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)
          if p.note!=none {p.note}
          if p.translated!=none {p.translated}
        }
      }
    }
    field("Figure legends",s("figure-legends"))
  }
}
