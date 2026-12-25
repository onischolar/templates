#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {

  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{[Doctor of Philosophy]}else{[Master of Science]}
  let uptr(x)=upper(x.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let led=9.65pt
  let lh=12pt+led
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:35mm,bottom:20mm),numbering:none)
  set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:led,spacing:led+lh)
  let cl(c,size:12pt,weight:"regular")=block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt,justify:false);text(size:size,weight:weight,c)}))
  {
    set par(first-line-indent:0pt,justify:false,leading:9.65pt,spacing:9.65pt)
    place(top+center,dy:73pt,cl(upper(meta.title),size:14pt))
    place(top+center,dy:214.7pt,stack(dir:ttb,spacing:9.65pt,cl([by]),cl(names),..if named{g("prior_degrees").split("\n").filter(x=>x!="").map(x=>cl(x))}else{()}))
    place(top+center,dy:485.2pt,stack(dir:ttb,spacing:9.65pt,cl([Submitted to the Institute for Graduate Studies in]),cl([Science and Engineering in partial fulfillment of]),cl([the requirements for the degree of]),cl(degree)))
    place(top+center,dy:637.1pt,stack(dir:ttb,spacing:9.65pt,cl([Graduate Program in #g("department")]),cl([Boğaziçi University]),cl(g("year"))))
    v(1pt,weak:false)
    next()
  }
  metadata("boun-front")
  counter(page).update(2)
  let head(roman:true)=context{
    let start=query(metadata.where(value:if roman{"boun-front"}else{"boun-body"})).first().location().page()
    let n=here().page() - start + if roman{2}else{1}
    align(right,text(size:12pt,if roman{numbering("i",n)}else{str(n)}))
  }
  set page(numbering:"i",header:head(),header-ascent:8mm,footer:none)
  if named{
    {
      set par(first-line-indent:0pt,leading:9.65pt,spacing:9.65pt)
      if has("approval"){s("approval")}else{
        place(top+center,dy:73pt,cl(upper(meta.title),size:14pt))
        v(240pt)
        [APPROVED BY:]
        v(44pt)
        let row(who,role:none)=grid(columns:(1fr,42mm),column-gutter:8mm,align:left+top,stack(dir:ttb,spacing:9.65pt,who,..if role!=none{(role,)}else{()}),line(length:42mm,stroke:(paint:black,thickness:.5pt,dash:"dotted")))
        let more=g("committee").split("\n").filter(x=>x!="")
        block(width:100%,inset:(left:36mm,right:12mm),{
          row(g("advisor"),role:[(Thesis Supervisor)])
          v(17pt)
          if g("coadvisor")!=""{row(g("coadvisor"),role:[(Thesis Co-Supervisor)]);v(17pt)}
          for i in range(if phd{4}else{2}){
            row(more.at(i,default:""))
            v(17pt)
          }
        })
        place(bottom+left,dy:-37pt,[DATE OF APPROVAL: #g("defense_date")])
      }
    }
    next()
    if has("dedication"){place(bottom+right,s("dedication"));v(1pt,weak:false);next()}
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  let front(t,outlined:true)={
    next()
    v(17.5pt,weak:false)
    show heading:h=>block(width:100%,above:0pt,below:2*lh+led,sticky:true,cl(h.body,size:14pt,weight:"bold"))
    heading(level:1,outlined:outlined,t)
  }
  if named and has("acknowledgements"){front([ACKNOWLEDGEMENTS]);s("acknowledgements")}
  if has("abstract"){
    front([ABSTRACT])
    cl(upper(meta.title),size:14pt,weight:"bold")
    v(2*lh+led)
    s("abstract")
  }
  if has("abstract-tr"){
    front([ÖZET])
    cl(uptr(g("title_tr",d:meta.title)),size:14pt,weight:"bold")
    v(2*lh+led)
    set text(lang:"tr")
    s("abstract-tr")
  }
  context if query(heading.where(outlined:true)).len()>0{
    front([TABLE OF CONTENTS],outlined:false)
    set par(first-line-indent:0pt,leading:led,spacing:led)
    let prelim=selector(heading.where(outlined:true)).before(<boun-start>)
    outline(title:none,target:prelim,depth:4,indent:auto)
    if query(heading.where(numbering:"1.1.",outlined:true)).len()>0{
      {show outline.entry.where(level:1):e=>{show text:upper;e};outline(title:none,target:heading.where(numbering:"1.1.",outlined:true),depth:4,indent:auto)}
    }
    let refs=selector(heading.where(numbering:none,outlined:true)).after(<boun-start>).before(<boun-appendix>)
    if query(refs).len()>0{outline(title:none,target:refs,depth:4,indent:auto)}
    let apps=selector(heading.where(outlined:true)).after(<boun-appendix>)
    if query(apps).len()>0{
      {show outline.entry.where(level:1):e=>{show text:upper;e};outline(title:none,target:apps,depth:4,indent:auto)}
    }
  }
  let listing(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    set par(first-line-indent:0pt,leading:led,spacing:led+lh)
    show outline.entry:set block(above:0pt,below:lh)
    outline(title:none,target:figure.where(kind:k,outlined:true))
  }
  listing([LIST OF FIGURES],image)
  listing([LIST OF TABLES],table)
  if has("symbols"){front([LIST OF SYMBOLS]);{set par(first-line-indent:0pt,spacing:led);s("symbols")}}
  if has("abbreviations"){front([LIST OF ACRONYMS/ABBREVIATIONS]);{set par(first-line-indent:0pt,spacing:led);s("abbreviations")}}
  next()
  set page(numbering:"1",header:head(roman:false))
  counter(page).update(1)
  [#metadata("boun-body") <boun-start>]
  counter(heading).update(0)
  let chapter=state("boun-chapter","")
  let num(n)={let c=chapter.get();if c==""{str(n)}else{[#c.#n]}}
  let reset(c)={
    chapter.update(c)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  set figure(numbering:num,gap:lh)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,context {
    let n=it.counter.display(it.numbering)
    [#it.supplement #n. #it.body#if not repr(it.body).contains(".]"){[.]}]
  }))
  show figure:set block(above:lh,below:lh)
  show figure.where(kind:table):set figure(gap:lh/2)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table.cell:c=>if repr(c.body).len()>85{align(left+top,c)}else{c}
  show table:t=>{
    if t.columns.len()>6{show table.cell:set text(size:10pt);t}else{t}
  }
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:1){f}else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=155mm
      let w=if equal{available}else{measure(t,width:available).width}
      // The continued caption is part of the repeated native header; the top rule is immediately below it.
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)}else{.5pt})
      show table.cell:c=>context {
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let n=[#chapter.at(f.location()).#f.caption.counter.at(f.location()).first()]
          block(width:w,above:0pt,below:0pt,align(center,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            [Table #n. #f.caption.body (cont.).]
          }))
        }else{[]}
        let gap=if continued{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if equal{w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.9pt))
            if equal{
              // Draw only the header-cell sides below the continued title.
              let ht=calc.max(..hd.children.map(x=>measure(if x.func()==table.cell{x.body}else{x},width:w/n - 8.4pt).height))+8.4pt
              for k in range(n+1){place(top+left,dx:k*w/n,dy:gap,line(start:(0pt,0pt),end:(0pt,ht),stroke:.5pt))}
            }
          }
          if continued{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#num(n))],supplement:[Equation])
  show math.equation:set block(above:2pt,below:2pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
  set footnote.entry(clearance:12pt,separator:line(length:30%,stroke:.5pt))
  set list(marker:[●],indent:.63cm,body-indent:.63cm)
  set enum(indent:.63cm,body-indent:.63cm)
  show quote.where(block:true):it=>block(inset:(left:1.25cm),it.body)
  let capwords(c)=if c.has("text"){
    c.text.split(" ").enumerate().map(((i,w))=>if w==""{w}else if i>0 and lower(w) in ("a","an","the","of","for","and","or","in","to","with","at","by","on"){lower(w)}else{upper(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(capwords).join()}else{c}
  {
    set heading(numbering:"1.1.")
    show heading.where(level:1):h=>{
      next()
      v(17.5pt,weak:false)
      let n=counter(heading).at(h.location()).first()
      reset(str(n))
      block(width:100%,above:0pt,below:2*lh+led,sticky:true,cl([#n.#box(width:8pt) #upper(h.body)],size:14pt,weight:"bold"))
    }
    show heading.where(level:2):h=>block(width:100%,above:led+lh,below:led+lh,sticky:true,cl([#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:8pt) #capwords(h.body)],weight:"bold"))
    show heading.where(level:3):h=>block(width:100%,above:led+lh,below:led+lh,sticky:true,strong([#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:8pt) #capwords(h.body)]))
    show heading.where(level:4):hd=>[#h(-1cm)#underline(text(weight:"regular",[#numbering(hd.numbering,..counter(heading).at(hd.location()))#box(width:8pt) #capwords(hd.body).])) ]
    oni-run-in-headings(s("body"),levels:(4,))
  }
  if has("bibliography") or has("bib_manual"){
    front([REFERENCES])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:led,entry-spacing:led+lh,hanging-indent:1cm)}else{s("bib_manual")}
  }
  [#metadata("boun-appendix") <boun-appendix>]
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[APPENDIX #numbering("A",ns.pos().first()):]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{
      next()
      v(17.5pt,weak:false)
      let n=counter(heading).at(h.location()).first()
      reset(numbering("A",n))
      block(width:100%,above:0pt,below:2*lh+led,sticky:true,cl([APPENDIX #numbering("A",n):  #upper(h.body)],size:14pt,weight:"bold"))
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Appendix]}
    a
  }
}
