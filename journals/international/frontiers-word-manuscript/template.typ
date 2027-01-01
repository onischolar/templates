#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  if meta.is_blind{
    for k in ("ethics","competing-interests","data-availability","funding"){slots.insert(k,slots.at(k+"-blind",default:none))}
  }
  let supp=meta.at("supplementary_manuscript",default:false)
  let named=not meta.is_blind and not supp
  let authors=if named {meta.authors} else {()}
  let names=authors.map(a=>a.name)
  let affiliates(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let affs=authors.map(affiliates).flatten().dedup()
  let paper-title=if supp {"Supplementary Material"} else {meta.title}
  set document(title:paper-title,author:names)
  set page(paper:"us-letter",margin:(left:64.1pt,right:59.05pt,top:56.9pt,bottom:56.9pt),
    foreground:context pdf.artifact({
      let n=counter(page).get().first()
      if n==1 {place(top+left,dx:64.1pt,dy:if supp {42pt} else {20.1pt},image("frontiers-word-mark.png",width:108.85pt))}
      else if not supp {
        place(top+right,dx:-66pt,dy:if calc.even(n) {751pt} else {745.3pt},text(size:12pt,str(n)))
        if calc.even(n) {place(top+left,dx:62.8pt,dy:752pt,text(size:12pt,[This is a provisional file, not the final typeset article]))}
      }
    }))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,hyphenate:true,top-edge:.8em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:16.2pt,leading:4.2pt)
  set par.line(numbering:if supp or not meta.at("line_numbers",default:true) {none} else {"1"},number-align:left,number-clearance:13pt)
  show par.line: set text(size:11pt,weight:"regular")
  show regex("\\S{34,}"): token=>token.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  set heading(numbering:(..args)=>box(width:28.35pt,[#numbering("1.1",..args.pos())]))
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:16.2pt,below:10.2pt,sticky:true)
  show heading.where(level:2): set block(below:14.2pt)
  show heading.where(level:3): set block(below:10.2pt)
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  set math.equation(numbering:if supp {"(S1)"} else {"(1)"})
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else if supp and e!=none and e.func()==figure and e.kind in (image,table) {
      link(e.location(),[#e.supplement #numbering("1",..counter(figure.where(kind:e.kind)).at(e.location()))])
    } else {it}
  }
  show figure: set par.line(numbering:none)
  show figure: it=>{show regex("\\([a-z]\\)"): t=>upper(t.text); it}
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure(numbering:"1",supplement:[Supplementary Figure]) if supp
  show figure.where(kind:table): set figure(numbering:"1",supplement:[Supplementary Table]) if supp
  set figure.caption(separator:[. ])
  show figure.caption: set text(size:12pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none {[]} else {strong([#it.supplement #it.counter.display(it.numbering). ])}
    align(left,block(sticky:it.kind == table,width:100%,[#prefix#it.body]))
  }
  set table(stroke:(_,y)=>(top:if y==0 {0.5pt},bottom:if y==0 {0.5pt}),inset:(x:4pt,y:3pt))
  show table: set text(size:12pt)
  show table: set par(first-line-indent:0pt,leading:3pt)
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.5pt),it))
  let notenum(loc)=context str(counter(footnote).at(loc).first() - query(selector(<frontiers-inline-note>).before(loc)).len())
  show footnote: f=>context {
    let loc=f.location(); let dest=query(<frontiers-print-note>).find(a=>a.value==loc)
    if dest==none {super(notenum(loc))} else {link(dest.location(),super(notenum(loc)))}
  }
  show footnote.entry: f=>context {
    let loc=f.note.location()
    if not query(<frontiers-inline-note>).any(a=>a.value==loc) {
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:3.6pt)
      set par.line(numbering:none)
      [#metadata(loc) <frontiers-print-note>#link(loc,super(notenum(loc)))#h(.45em)#f.note.body]
    }
  }
  show raw: set text(font:mono-stack,size:10pt)
  show raw.where(block:true): oni-raw-block
  block({
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:4.2pt,spacing:10pt)
    v(if supp {49pt} else {27pt})
    block(width:100%,sticky:authors.len()>0,align(center,{
      set par.line(numbering:none)
      text(size:16pt,weight:"bold",style:if supp {"italic"} else {"normal"},paper-title)
    }))
    v(if supp {6pt} else {19pt})
    if named and authors.len()>0 {
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      block(text(weight:"bold",authors.map(a=>{
        let id=affiliates(a).map(s=>str(affs.position(x=>x==s)+1)).join(",")
        let tags=if a.at("corresponding",default:false) and id!="" {id+",*"} else if a.at("corresponding",default:false) {"*"} else {id}
        let p=a.at("present_address",default:"")
        [#a.name#if tags!="" {super(tags)}#if p!="" {super("†")}]
      }).join(", ",last:" and ")))
      for (i,a) in affs.enumerate() {block([#super(str(i+1))#a])}
      if corr.len()>0 {
        block(strong([\* Correspondence:]))
        for a in corr {
          block([#a.name#if a.at("email",default:"")!="" {linebreak(); link("mailto:"+a.email,a.email)}])
        }
      }
      for a in authors {
        let place=a.at("present_address",default:"")
        if place!="" {block([† #a.name: #place])}
      }
      if "author-note" in slots {slots.at("author-note")}
    }
    if not supp and meta.keywords_list.len()>0 {
      block(strong([Keywords: #meta.keywords_list.join(", ")]))
    }
    if not supp {
      context {
        let w=meta.at("word_count",default:"")
        let f=query(figure.where(kind:image)).len(); let t=query(figure.where(kind:table)).len()
        if w!="" or f+t>0 {block(text(size:10pt)[#if w!="" {[Word count: #w. ]}Figures: #f. Tables: #t.])}
      }
    }
  })
  if not supp and "abstract" in slots {
    block(above:12pt,below:12pt,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:4.2pt,justify:true)
      block(sticky:true)[*Abstract*]
      set heading(numbering:none)
      show heading: set block(above:6pt,below:3pt)
      show heading: set text(size:12pt)
      slots.abstract
      let trial=meta.at("trial_registration",default:"")
      let url=meta.at("trial_registration_url",default:"")
      if trial!="" or url!="" {block([*Clinical trial registration:* #trial#if url!="" {[ #link(url)]}])}
    })
  }
  if not supp and "life-science-identifiers" in slots {slots.at("life-science-identifiers")}
  let body=slots.body
  let parts=if body.func() == [].func() {body.children} else {(body,)}
  let results=false
  for p in parts {
    if p.func()==heading and p.depth==1 { results=not supp and lower(p.body.at("text",default:"")) in ("results","results and discussion") }
    if results {
      show footnote: f=>context [ (#f.body)#metadata(f.location()) <frontiers-inline-note>]
      p
    } else {p}
  }
  for (lbl,k,ok) in (
    ([Conflict of Interest Statement],"competing-interests",not supp),
    ([Author Contributions],"credit",named),
    ([Funding],"funding",not supp),
    ([Acknowledgments],"acknowledgements",named),
    ([Ethics Statement],"ethics",not supp),
    ([Supplemental Data],"supplementary-information",not supp),
    ([Data Availability Statement],"data-availability",not supp),
    ([Generative AI Statement],if meta.is_blind {"ai-declaration-blind"} else {"ai-declaration"},not supp),
  ) {if ok and slots.at(k,default:none) not in (none,[],[ ]) {heading(numbering:none,lbl); slots.at(k)}}
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:4.2pt,entry-spacing:5pt)
  }
  if "tables" in slots {slots.at("tables")}
  if "figure-captions" in slots {heading(numbering:none)[Figure captions]; slots.at("figure-captions")}
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    slots.appendix
  }
}
