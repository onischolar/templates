#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let g(k, d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  if g("output_part",d:"article")=="supplement" {
    set document(title:meta.title,author:authors.map(a=>a.name))
    set page(paper:"us-letter",margin:1in,numbering:"1")
    set text(font:latin-serif,size:11pt,lang:"en",hyphenate:true)
    set par(leading:3pt,spacing:6pt,justify:true)
    align(center,text(size:15pt,weight:"bold",[Supplementary Material: #meta.title]))
    if authors.len()>0 {align(center,authors.map(a=>a.name).join(", "))}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    if has(s("supplementary-material")) {s("supplementary-material")}
    if has(s("appendix")) {block(above:6pt,text(style:"italic")[The appendix remains in the Paper export; it is not part of this separate supplementary-material file.])}
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt,hanging-indent:12pt)}
      else {s("bib_manual")}
    }
    return
  }
  let units-of(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!="" {u.name_en} else {u.name}).filter(x=>x!="").dedup()
  let units = authors.map(units-of).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))

  let track = g("submission_track",d:"Research Paper Track")
  let event = [AAMAS 2027, 3–7 May 2027, Hanoi, Vietnam]
  let serif = ("Linux Libertine O",) + latin-serif
  let sans = ("Linux Biolinum O",) + latin-sans
  set page(paper:"us-letter",margin:(x:54pt,top:82pt,bottom:74pt),columns:2,numbering:none,
    header: {
      set text(font:sans,size:7pt)
      grid(columns:(1fr,1fr),align:(left,right),track,event)
    },header-ascent:14pt)
  set columns(gutter:24pt)
  set text(font:serif,lang:"en",size:9pt,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:9pt,all:false),leading:2pt,spacing:2pt,justify:true)
  let front = {
    set par(first-line-indent:0pt,leading:2.7pt,justify:false)
    align(center,text(font:sans,size:17.2pt,weight:"bold",meta.title))
    v(6pt)
    if blind {
      align(center,text(size:12pt,[Anonymous Author(s)]))
      if has(g("submission_id")) {v(1pt);align(center,text(size:12pt,[Submission Id: #g("submission_id")]))}
    } else {
      let cards = authors.map(a=>align(center,block({
        set text(size:10pt)
        text(size:12pt,a.name)
        for u in units-of(a) {linebreak();u}
        if has(a.at("email",default:"")) {linebreak();link("mailto:"+a.email,a.email)}
      })))
      if cards.len()>0 {
        for row in cards.chunks(3) {
          grid(columns:row.map(_=>1fr),column-gutter:10pt,row-gutter:4pt,..row)
          v(3pt)
        }
      }
    }
  }
  place(top+left,scope:"parent",float:true,clearance:7pt,block(width:100%,front))
  set heading(numbering:"1.1")
  show heading.where(level:1):set block(above:7pt,below:3pt,sticky:true)
  show heading.where(level:1):set text(size:11pt,weight:"bold")
  show heading.where(level:2):set block(above:6pt,below:3pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set block(above:5pt,below:2pt,sticky:true)
  show heading.where(level:3):set text(size:9pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:9pt,weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt,justify:false)
  let section(t,x)={heading(t,numbering:none);x}
  if has(s("abstract")) {section([Abstract],s("abstract"))}
  if meta.keywords_list.len()>0 {section([Keywords],meta.keywords_list.join(", "))}
  block(above:5pt,below:5pt,{
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:2pt,justify:true)
    strong[ACM Reference Format:]
    linebreak()
    if blind {[Anonymous Author(s).]} else if authors.len()>0 {[#authors.map(a=>a.name).join(", ",last:", and ").]}
    [ 2027. #meta.title. In #emph[Proc. of the 26th International Conference on Autonomous Agents and Multiagent Systems (AAMAS 2027), Hanoi, Vietnam, 3–7 May 2027], IFAAMAS, #context counter(page).final().first() pages.]
  })
  place(bottom+left,scope:"column",float:true,clearance:5pt,block(width:100%,{
    set text(size:7pt)
    set par(first-line-indent:0pt,leading:1pt,justify:false)
    line(length:36pt,stroke:.5pt)
    v(2pt)
    grid(columns:(36pt,1fr),column-gutter:4pt,align:(left,top),box(stroke:.5pt,inset:3pt,link("https://creativecommons.org/licenses/by/4.0/")[CC BY]),link("https://creativecommons.org/licenses/by/4.0/")[This work is licensed under a Creative Commons Attribution International 4.0 License.])
    v(3pt)
    [#emph[Proc. of the 26th International Conference on Autonomous Agents and Multiagent Systems (AAMAS 2027), M. Baldoni, F. Fang, W. Yeoh, N. Yorke-Smith (eds.), 3–7 May 2027, Hanoi, Vietnam.] © 2027 International Foundation for Autonomous Agents and Multiagent Systems (#link("https://www.ifaamas.org")[www.ifaamas.org]).]
  }))
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  set figure(gap:4pt)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  slots.body
  if not blind and has(s("acknowledgements")) {section([Acknowledgments],s("acknowledgements"))}
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)} else if has(s("bib_manual")) {s("bib_manual")}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  if has(s("supplementary-material")) { block(width:100%,above:6pt,text(style:"italic")[Supplementary material is not included in this article. Select Supplementary material to export it separately if the conference permits it.]) }
}
