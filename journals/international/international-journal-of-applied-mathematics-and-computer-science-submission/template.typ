#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let run=if has(g("running_title")){g("running_title")}else{
    let w=meta.title.split(" ")
    w.slice(0,calc.min(w.len(),7)).join(" ")+(if w.len()>7{" …"}else{""})
  }
  let short-name(n)={
    let a=n.split(" ")
    if a.len()>1{a.slice(0,-1).filter(x=>x!="").map(x=>x.first()+".").join(" ")+" "+a.last()}else{n}
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:20.5mm,top:38.5mm,bottom:22mm),columns:2,
    header-ascent:19pt,
    header:context{
      set text(size:10pt)
      let pn=counter(page).get().first()
      if pn==1{[Int. J. Appl. Math. Comput. Sci.]}else if calc.rem(pn,2)==1{[#run #h(1fr) #strong(str(pn))]}else{
        [#strong(str(pn)) #h(1fr) #if au.len()>0{if au.len()>2{short-name(au.first().name);[ #emph[et al.]]}else{au.map(a=>short-name(a.name)).join(" and ")}}]
      }
    })
  set columns(gutter:7mm)
  set text(font:latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:7mm,leading:2pt,spacing:5pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:2):set block(above:10pt,below:6pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  let run-heading(h)=context{
    strong([#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#(h.body). ])
  }
  show heading.where(level:2):run-heading
  show heading.where(level:3):run-heading
  show heading.where(level:4):run-heading

  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let layout(p)={
    let cap=block(width:100%,sticky:p.above,above:5pt,below:5pt,align(center,text(size:9pt,[
      #(p.number). #p.title#if plain(p.title)!="" and plain(p.title).last() not in (".","?","!"){[.]}
      #if p.translated!=none{linebreak();p.translated}
    ])))
    if p.above{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:4pt,text(size:9pt,p.note))}
    p.footnotes
  }
  show: oni-figures.with(layout:layout)
  set table(align:left+top,inset:3pt,stroke:(left:none,right:none,top:none,bottom:none))
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.8pt))
  show table:set text(size:9pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  place(top,scope:"parent",float:true,{
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:3pt)
    v(42pt)
    block(width:100%,below:19pt,align(center,text(size:12pt,weight:"bold",upper(meta.title))))
    if au.len()>0{
      let affs=au.map(a=>a.at("affiliation",default:"")).filter(x=>has(x)).dedup()
      block(width:100%,below:22pt,align(center,au.map(a=>{
        let af=a.at("affiliation",default:"")
        [#smallcaps(a.name)#if has(af){super(numbering("a",affs.position(x=>x==af)+1))}#if a.at("corresponding",default:false){super[\*]}]
      }).join(", ")))
      for (i,af) in affs.enumerate(){
        block(width:100%,above:6pt,align(center,text(size:9pt,[#super(numbering("a",i+1)) #af])))
        for a in au.filter(a=>a.at("affiliation",default:"")==af and has(a.at("email",default:""))){
          align(center,text(size:9pt,[e-mail: #link("mailto:"+a.email,a.email)]))
          parbreak()
        }
      }
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      block(width:100%,inset:(x:21pt),above:18pt,{
        set text(size:9pt)
        set par(justify:true,first-line-indent:0pt,leading:2pt,spacing:5pt)
        s("abstract")
        if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
      })
    }
    v(20pt)
  })
  // Native notes stay outside the full-width floating block.
  if named and au.any(a=>a.at("corresponding",default:false)){
    let contacts=au.filter(a=>a.at("corresponding",default:false))
    block(width:100%,text(size:8pt,[Correspondence: #contacts.map(a=>a.name).join(", ")#footnote(numbering:_=>"*",[Corresponding author: #contacts.map(a=>[ #a.name#if has(a.at("email",default:"")){[, #a.email]}]).join("; ")])]))
    counter(footnote).update(0)
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  oni-run-in-headings(s("body"),levels:(2,3,4))
  if has(s("conclusion")){heading([Conclusion]);s("conclusion")}
  if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("ai-declaration"))){
    align(center,heading(numbering:none,[Acknowledgment]))
    s("acknowledgements")
    s("funding")
    s("ai-declaration")
  }else if has(s("ai-declaration")){heading(numbering:none,[AI disclosure]);s("ai-declaration")}
  if has(s("competing-interests")){heading(numbering:none,[Competing interests]);s("competing-interests")}
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    align(center,heading(numbering:none,[References]))
    set text(size:9pt)
    set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:3pt)
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"hanging",hanging-indent:4mm,leading:2pt,entry-spacing:3pt)
  }
  if named and has(s("author-biography")){
    set text(size:9pt)
    s("author-biography")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",..n.pos())#linebreak()]}else{numbering("A1.1.",..n.pos())})
    show heading.where(level:1):set align(center)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      for k in ("theorem","lemma","proposition","corollary","definition","example","remark","algorithm"){counter(figure.where(kind:k)).update(0)}
      h
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1))#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    show figure.where(kind:"theorem"):set figure(numbering:nr)
    show figure.where(kind:"lemma"):set figure(numbering:nr)
    show figure.where(kind:"proposition"):set figure(numbering:nr)
    show figure.where(kind:"corollary"):set figure(numbering:nr)
    show figure.where(kind:"definition"):set figure(numbering:nr)
    show figure.where(kind:"example"):set figure(numbering:nr)
    show figure.where(kind:"remark"):set figure(numbering:nr)
    show figure.where(kind:"algorithm"):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    oni-run-in-headings(s("appendix"),levels:(3,4))
  }
}
