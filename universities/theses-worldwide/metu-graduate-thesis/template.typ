#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")={
    let v=meta.at(k,default:d)
    str(if v==none{if d==none{""}else{d}}else{v})
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{[Doctor of Philosophy]}else{[Master of Science]}
  let degree-tr=if phd{[Doktora]}else{[Yüksek Lisans]}
  let uptr(x)=upper(x.replace("i","İ").replace("ı","I"))
  let next()=pagebreak(weak:true)
  let led=if g("spacing")=="single"{1.8pt}else{8.7pt}
  let line-height=12pt+led
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(inside:4cm,outside:2.5cm,top:35mm,bottom:40.5mm),numbering:none)
  set par(first-line-indent:0pt,justify:true,leading:led,spacing:line-height)
  let cl(c,weight:"regular")=block(width:100%,above:0pt,below:0pt,align(center,text(weight:weight,c)))
  {
    set par(leading:1.8pt,spacing:1.8pt,justify:false)
    cl(upper(meta.title))
    place(top+center,dy:99pt,stack(dir:ttb,spacing:1.8pt,cl([A THESIS SUBMITTED TO]),cl([THE GRADUATE SCHOOL OF NATURAL AND APPLIED SCIENCES]),cl([OF]),cl([MIDDLE EAST TECHNICAL UNIVERSITY])))
    place(top+center,dy:269pt,stack(dir:ttb,spacing:16.7pt,cl([BY]),cl(upper(names))))
    place(top+center,dy:412pt,stack(dir:ttb,spacing:1.8pt,cl([IN PARTIAL FULFILLMENT OF THE REQUIREMENTS]),cl([FOR]),cl(upper([THE DEGREE OF #degree])),cl([IN]),cl(upper(g("department")))))
    place(top+center,dy:596pt,cl(upper(g("date_month"))))
    next()
    v(1pt,weak:false)
    pagebreak()
  }
  if named{
    {
      set par(leading:1.8pt,spacing:1.8pt)
      if has("approval"){s("approval")}else{
        cl([Approval of the thesis:])
        v(27.6pt)
        cl(upper(meta.title),weight:"bold")
        v(27.6pt)
        [submitted by #strong(names) in partial fulfillment of the requirements for the degree of #strong[#degree#if g("department")!=""{[ in #g("department") Department]}], #strong[Middle East Technical University] by,]
        let sign(who,role)=grid(columns:(1fr,35mm),column-gutter:8mm,align:left+top,stack(dir:ttb,spacing:1.8pt,who,role),align(bottom,line(length:35mm,stroke:.35pt)))
        v(14pt)
        sign(g("dean"),[Dean, Graduate School of Natural and Applied Sciences])
        v(14pt)
        sign(g("chair"),[Head of Department#if g("department")!=""{[, #g("department")]}])
        v(14pt)
        sign(g("advisor"),[Supervisor,#if g("department")!=""{[ #g("department"),]} METU])
        if g("coadvisor")!=""{v(14pt);sign(g("coadvisor"),[Co-Supervisor#if g("coadvisor_institution")!=""{[, #g("coadvisor_institution")]}])}
        v(14pt)
        strong[Examining Committee Members:]
        v(10pt)
        let members=g("committee").split("\n").filter(x=>x!="")
        for i in range(if phd{5}else{3}){
          let m=members.at(i,default:"").split("|")
          sign(m.first(default:""),m.at(1,default:""))
          v(12pt)
        }
        align(right,[Date: #g("defense_date")])
      }
    }
    next()
  }
  counter(page).update(if named{4}else{3})
  metadata("metu-front")
  let footer(roman:true)=context{
    let start=query(metadata.where(value:if roman{"metu-front"}else{"metu-body"})).first().location().page()
    let p=here().page()
    let n=p - start+if roman{if named{4}else{3}}else{1}
    let blank=query(metadata.where(value:"metu-blank")).any(m=>m.location().page()==p) and not query(heading.where(level:1)).any(h=>h.location().page()==p)
    if not blank{align(center,text(if roman{numbering("i",n)}else{str(n)}))}
  }
  set page(numbering:"i",footer:footer(),footer-descent:5.5mm)
  if named{
    v(1fr)
    if has("declaration"){s("declaration")}else{
      strong[I declare that all information given in this thesis was obtained and presented in accordance with academic rules and ethical conduct. As required by those rules, I have fully cited and referenced all material and results that are not original to this work.]
      v(34pt)
      grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:left+top,[],[Name, Surname:],names,[],[Signature:],[])
    }
    v(80pt)
    next()
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  let front(t,outlined:true,space:line-height)={
    next()
    show heading:h=>block(width:100%,above:0pt,below:space,sticky:true,cl(h.body,weight:"bold"))
    heading(level:1,outlined:outlined,t)
  }
  let abs(tr:false)={
    front(if tr{[ÖZ]}else{[ABSTRACT]},space:2*line-height)
    let ttl=if tr{uptr(g("title_tr",d:meta.title))}else{upper(meta.title)}
    {set par(leading:1.8pt,spacing:1.8pt);cl(ttl,weight:"bold")}
    v(28.8pt)
    {
      set par(leading:1.8pt,spacing:1.8pt)
      if named{cl(g("author_reverse",d:names))}
      cl([#if tr{degree-tr}else{degree}#if g(if tr{"department_tr"}else{"department"})!=""{[, #g(if tr{"department_tr"}else{"department"})]}])
      if named and g("advisor")!=""{
        cl([#if tr{[Tez Danışmanı:]}else{[Supervisor:]} #g(if tr{"advisor_tr"}else{"advisor"},d:g("advisor"))])
        if g("coadvisor")!=""{cl([#if tr{[Ortak Tez Danışmanı:]}else{[Co-Supervisor:]} #g(if tr{"coadvisor_tr"}else{"coadvisor"},d:g("coadvisor"))])}
      }
      v(28.8pt)
      context cl([#if g(if tr{"date_tr"}else{"date_month"})!=""{[#g(if tr{"date_tr"}else{"date_month"}), ]}#counter(page).final().first() #if tr{[sayfa]}else{[pages]}])
    }
    v(2*line-height)
    if tr{set text(lang:"tr");s("abstract-tr")}else{s("abstract")}
    let kw=if tr{g("keywords_tr")}else{meta.keywords_list.join(", ")}
    if kw not in (none,"",[],[ ]){block([#if tr{[Anahtar Kelimeler:]}else{[Keywords:]} #kw])}
  }
  if has("abstract"){abs()}
  if has("abstract-tr"){abs(tr:true)}
  if named and has("dedication"){next();place(center+horizon,s("dedication"));v(1pt,weak:false);next()}
  if named and has("acknowledgements"){front([ACKNOWLEDGMENTS],space:2*line-height);s("acknowledgements")}
  if named and has("preface"){front([PREFACE],space:2*line-height);s("preface")}
  context if query(heading.where(outlined:true)).len()>0{
    front([TABLE OF CONTENTS],space:2*line-height)
    let frontsel=selector(heading.where(outlined:true)).before(<metu-body-start>)
    outline(title:none,target:frontsel,depth:4,indent:auto)
    if query(heading.where(numbering:"1.1.",outlined:true)).len()>0{
      block([CHAPTERS])
      {show outline.entry.where(level:1): e=>{show text:upper;e};outline(title:none,target:heading.where(numbering:"1.1.",outlined:true),depth:4,indent:auto)}
    }
    let tail=selector(heading.where(numbering:none,outlined:true)).after(<metu-body-start>).before(<metu-app-start>)
    if query(tail).len()>0{outline(title:none,target:tail,depth:4,indent:auto)}
    if query(heading.where(numbering:"A.",outlined:true)).len()>0{
      block([APPENDICES])
      outline(title:none,target:heading.where(numbering:"A.",outlined:true),depth:4,indent:auto)
    }
    let post=selector(heading.where(numbering:none,outlined:true)).after(<metu-app-start>)
    if query(post).len()>0{outline(title:none,target:post,depth:4,indent:auto)}
  }
  let listing(t,k,sub)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t,space:2*line-height)
    block(sub)
    outline(title:none,target:figure.where(kind:k,outlined:true))
  }
  listing([LIST OF TABLES],table,[TABLES])
  listing([LIST OF FIGURES],image,[FIGURES])
  if has("abbreviations"){front([LIST OF ABBREVIATIONS]);block([ABBREVIATIONS]);v(led);s("abbreviations")}
  if has("symbols"){front([LIST OF SYMBOLS]);block([SYMBOLS]);v(led);s("symbols")}
  next()
  metadata("metu-blank")
  pagebreak(to:"odd",weak:true)
  set page(numbering:"1",footer:footer(roman:false))
  counter(page).update(1)
  [#metadata("metu-body") <metu-body-start>]
  counter(heading).update(0)
  let chapter=state("metu-chapter","")
  let num(n)={let c=chapter.get();if c==""{str(n)}else{[#c.#n]}}
  let reset(c)={
    chapter.update(c)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let odd()={next();metadata("metu-blank");pagebreak(to:"odd",weak:true)}
  set figure(numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:true,align(center,context {
    let n=it.counter.display(it.numbering)
    [#it.supplement #n. #emph(it.body)]
  }))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:1){f}else{
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=145mm
      let w=if equal{available}else{measure(t,width:available).width}
      // The continued caption is part of the repeated native header; the top rule is immediately below it.
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let cap=if continued{
          let n=[#chapter.at(f.location()).#f.caption.counter.at(f.location()).first()]
          block(width:w,above:0pt,below:0pt,align(center,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            [Table #n (continued) #emph(f.caption.body)]
          }))
        }else{[]}
        let gap=if continued{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if equal{w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.9pt))
          }
          if continued{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#num(n))],supplement:[Equation])
  show math.equation:set block(above:6pt,below:6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:true)
  set footnote.entry(clearance:12pt,separator:line(length:100%,stroke:.5pt))
  set list(marker:[●],indent:.63cm,body-indent:.63cm)
  set enum(indent:.63cm,body-indent:.63cm)
  show quote.where(block:true):it=>block(inset:(left:1.25cm),it.body)
  {
    set heading(numbering:"1.1.")
    show heading.where(level:1):h=>{
      odd()
      let n=counter(heading).at(h.location()).first()
      reset(str(n))
      block(width:100%,above:0pt,below:2*line-height+4pt,sticky:true,{
        cl([CHAPTER #n],weight:"bold")
        v(2*line-height+4pt)
        cl(upper(h.body),weight:"bold")
      })
    }
    show heading.where(level:2):h=>block(above:led+8pt,below:led+8pt,sticky:true,h)
    show heading.where(level:3):h=>block(above:led+8pt,below:led+8pt,sticky:true,h)
    show heading.where(level:4):h=>block(above:led+8pt,below:led+8pt,sticky:true,h)
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    odd()
    front([REFERENCES])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  [#metadata("metu-app-origin") <metu-app-start>]
  if has("appendix"){
    odd()
    front([APPENDICES],outlined:false)
    counter(heading).update(0)
    set heading(numbering:"A.")
    show heading.where(level:1):h=>context{
      if counter(heading).at(h.location()).first()!=1{odd()}
      let n=counter(heading).at(h.location()).first()
      reset(numbering("A",n))
      block(width:100%,above:led,below:line-height,sticky:true,strong([#numbering("A.",n) #h.body]))
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Appendix]}
    a
  }
  if not phd and named and has("biography"){block(width:100%,above:6pt,below:6pt,[The curriculum vitae is included in the doctoral dissertation format. Select Doctorate if applicable.])}
  if phd and named and has("biography"){
    odd()
    front([CURRICULUM VITAE])
    set heading(outlined:false,numbering:none)
    show heading:h=>block(above:line-height,below:led,sticky:true,strong(upper(h.body)))
    block(strong[PERSONAL INFORMATION])
    grid(columns:(auto,1fr),column-gutter:8pt,align:left+top,[Surname, Name:],g("author_reverse",d:names))
    v(line-height)
    s("biography")
  }
}
