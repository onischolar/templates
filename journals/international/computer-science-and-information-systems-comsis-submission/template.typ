#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let blind = meta.is_blind
  let authors = if blind {()} else {meta.authors}
  let named = authors.map(a => a.name)
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, [], [ ], "")
  let f(k) = meta.at(k, default: "")
  let aff(a) = a.affiliation_list.map(u => if u.at("name_en", default: "") != "" {u.name_en} else {u.name}).filter(x => x != "").dedup()
  let units = authors.map(aff).flatten().dedup()
  let title = meta.title
  let assert-short-title = f("running_title")
  let running = if has(assert-short-title) {assert-short-title} else {title}
  let first-name = if authors.len() > 0 {authors.first().name + if authors.len() > 1 {" et al."} else {""}} else {""}
  set document(title: title, author: named)
  set text(font: ("Times New Roman",) + latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  let letter = f("paper") == "us-letter"
  set page(paper: if letter {"us-letter"} else {"a4"}, margin: (x: if letter {(8.5in - 125mm)/2}else{42.5mm}, y: if letter {(11in - 197mm)/2}else{50mm}), numbering:none, header: context {
    let p = counter(page).get().first()
    set text(size:9pt)
    set par(justify:false, first-line-indent:0pt, leading:2pt)
    if p == 1 {
      align(left, [Computer Science and Information Systems])
    } else {
      let visible = if calc.odd(p) {running} else {first-name}
      let head = if has(visible) and measure(visible).width < 100mm {visible} else {""}
      if calc.odd(p) {grid(columns:(1fr,auto),align(right,head),h(4mm)+str(p))}
      else {grid(columns:(auto,1fr),str(p)+h(4mm),align(left,head))}
    }
  }, header-ascent: 6mm)
  set par(justify:true, first-line-indent:(amount:15pt,all:false), leading:2pt, spacing:2pt)
  set heading(numbering:"1.1.")
  show heading: set text(weight:"bold",size:10pt)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:1): set block(above:18pt,below:12pt,sticky:true)
  show heading.where(level:2): set block(above:15pt,below:8pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)): h => context {
    block(width:100%,sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      if h.numbering == none {h.body} else {grid(columns:(22pt,1fr),numbering(h.numbering,..counter(heading).at(h.location())),h.body)}
    })
  }
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)): set heading(numbering:none)
  show heading.where(level:3): hdr => [#text(weight:"bold",hdr.body). #h(2pt)]
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)): hdr => [#text(weight:"regular",style:"italic",hdr.body). #h(2pt)]
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell: set text(size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:5mm)
  show figure: set block(above:8mm,below:8mm)
  show figure.where(kind:image): set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:9pt)
  show figure.caption: c => context {
    let content = [#if c.numbering!=none {strong[#c.supplement #c.counter.display(c.numbering).]} #c.body]
    block(width:100%,sticky:c.kind==table,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
      if measure(content).width<=125mm {align(center,content)} else {content}
    })
  }
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else{r}
  }
  set footnote.entry(separator:line(length:50mm,stroke:.5pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  block(width:100%,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:4pt)
    align(center,text(size:14pt,weight:"bold",[#title#if not blind and has(f("extended_paper")) {footnote(f("extended_paper"))}]))
  })
  if authors.len()>0 {
    v(22pt)
    block(width:100%,{
      set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
      align(center,authors.map(a=>{
        let nums=aff(a).map(x=>str(units.position(y=>y==x)+1))
        let mark=if a.at("corresponding",default:false) {"*"}else{""}
        [#a.name#if nums.len()>0 or mark!="" {super(nums.join(",")+mark)}]
      }).join([, ],last:[ and ]))
      v(9pt)
      set text(size:9pt)
      for (i,u) in units.enumerate(){
        align(center,[#super(str(i+1)) #u])
        let e=authors.filter(a=>aff(a).contains(u)).map(a=>a.at("email",default:"")).filter(has)
        if e.len()>0 {align(center,e.join(", "))}
      }
      let unassigned=authors.filter(a=>aff(a).len()==0).map(a=>a.at("email",default:"")).filter(has)
      if unassigned.len()>0 {align(center,unassigned.join(", "))}
      if has(f("phone")) or has(f("fax")) {
        align(center,[#if has(f("phone")){[Tel.: #f("phone")]}#if has(f("phone")) and has(f("fax")){[; ]}#if has(f("fax")){[Fax: #f("fax")]}])
      }
    })
  }
  if has(s("abstract")) or has(meta.keywords) {
    v(25pt)
    pad(x:10mm,{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
      if has(s("abstract")) {[*Abstract.* #s("abstract")]}
      if has(meta.keywords) {parbreak();v(6pt);[*Keywords:* #meta.keywords]}
    })
  }
  v(9pt,weak:true)
  oni-run-in-headings(s("body"),levels:(3,4,5,6))
  if has(s("conclusion")) {heading[Conclusions];s("conclusion")}
  for (key,label) in (("acknowledgements","Acknowledgments"),("ai-disclosure","Declaration of generative AI use"),("funding","Funding"),("conflict-of-interest","Conflict of interest")) {
    if has(s(key)) and (not blind or key=="conflict-of-interest") {heading(numbering:none)[#label];s(key)}
  }
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:10pt)}
    else if has(s("bib_manual")) {text(size:9pt,s("bib_manual"))}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    oni-run-in-headings(s("appendix"),levels:(3,4,5,6))
  }
  if has(s("supplementary")) {heading(numbering:none)[Supplementary material];s("supplementary")}
}
