#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:14.7pt,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure: set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set align(center)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"(1)")
  let pair(label,content) = if has(content) {block(width:100%,[*#label:* #content])}
  let field(label,content) = if has(content) {heading(numbering:none,label);content}
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let author-name(a) = {
    let w=a.name.split(" ")
    let given=a.at("given_name",default:if w.len()>1 {w.slice(0,-1).join(" ")} else {""})
    let family=a.at("family_name",default:w.last())
    if has(given) { [#given ] }
    family
  }
  let author-info() = if named and au.len()>0 {
    let contacts=au.filter(a=>a.at("corresponding",default:false))
    block(width:100%,align.with(center)({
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
      block(width:100%,align.with(center)(text(size:10pt,[#if affs.len()>1 {super(str(i+1))} #a])))
    }
    if contacts.len()>0 {counter(footnote).update(0)} else {s("author-note")}
    for a in au {
      let email=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      if has(email) or has(orcid) {
        block(width:100%,align(center,text(size:10pt,[
          #a.name #if has(orcid) {[; ORCID: #orcid]} #if has(email) {[; #email]}
        ])))
      }
    }
  }
  let flow() = {
    if has(s("introduction")) {heading[Introduction];s("introduction")}
    s("body")
    if has(s("conclusion")) {heading[Conclusion];s("conclusion")}
    s("tables")
    s("figures")
  }
  let references() = if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
    heading[Literature]
    let manual=slots.at("bib_manual",default:none)
    if has(manual) {manual}
    let entries=slots.at("bib_entries",default:())
    oni-bib-default(mode:"hanging",entries:entries,leading:8.7pt,entry-spacing:8.7pt)
  }
  let funding()=if has(s("funding")) {s("funding")} else if meta.at("funding_status",default:"Unspecified")=="None" {[This research received no external funding.]}
  let conflict()=if has(s("competing-interests")) {s("competing-interests")} else if meta.at("conflict_status",default:"Unspecified")=="None" {[The authors declare no conflict of interest.]}
  if mode=="Cover letter" {
    block(width:100%,strong(meta.title))
    author-info()
    field("Cover letter",s("cover-letter"))
  } else {
    block(width:100%,text(size:10pt,style:"italic",kind))
    block(width:100%,text(size:16pt,weight:"bold",meta.title))
    author-info()
    field("Abstract",s("abstract"))
    if meta.keywords_list.len()>0 {pair("Keywords",meta.keywords_list.join(", "))}
    pair("Key contributions",s("highlights"))
    flow()
    if named {
      pair("Author Contributions",s("author-contributions"))
      pair("Funding",funding())
      pair("Acknowledgments",s("acknowledgements"))
      if has(s("cover-letter")) {block(above:6pt)[The cover letter is available from Export part → Cover letter.]}
    }
    pair("Ethical approval",s("ethics-statement"))
    pair("AI declaration",s("ai-declaration"))
    pair("Conflicts of Interest",conflict())
    pair("Data availability",s("data-availability"))
    references()
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    field("Figure legends",s("figure-legends"))
  }
}
