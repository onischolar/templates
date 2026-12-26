#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let genre=m("genre",d:"Thesis")
  let degree=if has(m("degree")){m("degree")}else if genre=="Thesis"{"Master of Science"}else{"Doctor of Philosophy"}
  let chair=if named{m("chair")}else{""}
  let members=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let provost=if named{m("provost")}else{""}
  let year=m("year")
  let fs=int(m("font_size",d:"12 pt").split(" ").first())*1pt
  let lead=1.3*fs
  let small=.15*fs
  let pitch=2.3*fs
  show: oni-academic-defaults.with(continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:6pt),align(left,[Table #counter(figure.where(kind:table)).display("1") (Continued)]))
  })
  show: oni-figures
  set document(title:if has(title){title}else{genre},author:if has(person){(person,)}else{()})
  set text(font:latin-serif,size:fs,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none,numbering:"i")
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let fresh()=pagebreak(weak:true)
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let lev(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let folio(fmt)=context {
    if fmt=="i" or counter(page).get().first()!=1{
      align(right,counter(page).display(fmt))
    }
  }
  let active=("abstract","public-abstract","dedication","frontispiece","acknowledgements","preface","abbreviations","body","bibliography","appendix","vita","endnotes").any(k=>has(s(k)))
  let pyramid(t)=context{
    let lines=()
    let row=""
    for w in t.split(regex("\\s+")){
      let allowed=if lines.len()==0{432pt}else{calc.max(150pt,measure(lines.last()).width - 4pt)}
      let trial=if row==""{w}else{row+" "+w}
      if row!="" and measure(trial).width>allowed{
        lines.push(row)
        row=w
      }else{row=trial}
    }
    if has(row){lines.push(row)}
    lines.join(linebreak())
  }
  let sign(name,role)=block(width:100%,{
    set par(first-line-indent:0pt,leading:small,spacing:small)
    line(length:100%,stroke:.5pt)
    linebreak()
    name.replace(regex("^Dr\\.\\s*"),"")
    linebreak()
    role
  })
  let signers=()
  if has(chair){signers.push(sign(chair,[Major Professor]))}
  for name in members{signers.push(sign(name,[Committee Member]))}
  if has(provost){signers.push(sign(provost,[Vice Provost of Graduate Studies]))}
  align(center,{
    set par(first-line-indent:0pt,leading:small,spacing:small)
    if has(title){
      {set par(leading:lead,spacing:lead);pyramid(upper(title))}
      v(pitch/2)
    }
    if has(person){[by];v(fs);person;v(pitch/2)}
    [A #lower(genre) submitted in partial fulfillment]
    linebreak()
    [of the requirements for the degree]
    v(fs)
    [of]
    v(fs)
    upper(degree)
    if has(m("program")){v(fs);[in];v(fs);m("program")}
    if signers.len()>0{
      v(pitch)
      align(left,[Approved:])
      v(pitch/2)
      let sign-gap=if signers.len()>=7{fs}else{pitch}
      let pairs=calc.floor(signers.len()/2)
      for i in range(pairs){
        grid(columns:(1fr,1fr),column-gutter:42pt,align:left+top,signers.at(2*i),signers.at(2*i+1))
        v(sign-gap)
      }
      if calc.rem(signers.len(),2)==1{
        align(center,block(width:46%,align(left,signers.last())))
      }
    }
    if active{v(1fr)}else{v(pitch)}
    [UTAH STATE UNIVERSITY]
    linebreak()
    [Logan, Utah]
    if has(year){v(fs);year}
  })
  let major(x,listed:true,after:lead)={
    set heading(numbering:none,outlined:listed,bookmarked:true,supplement:[Front matter])
    show heading:h=>block(width:100%,above:0pt,below:after,sticky:true,align(center,text(weight:"regular",upper(h.body))))
    heading(x)
  }
  let body=seq(s("body"))
  if active{
    fresh()
    set page(header:folio("i"),header-ascent:18pt)
    fresh()
    if has(person) and has(year){
      v(1fr)
      align(center,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        [Copyright © #person #year]
        linebreak()
        [All Rights Reserved]
      })
      v(1fr)
      fresh()
    }
    if has(s("abstract")){
      major([Abstract],after:pitch)
      align(center,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        if has(title){pyramid(title);v(fs)}
        [by]
        v(fs)
        [#person#if has(person){[, ]}#degree]
        linebreak()
        [Utah State University#if has(year){[, #year]}]
      })
      v(pitch)
      {
        set par(first-line-indent:0pt,leading:small,spacing:small)
        if has(chair){[Major Professor: #chair];linebreak()}
        if has(m("department")){[#m("program_label",d:"Department"): #m("department")]}
      }
      v(pitch)
      s("abstract")
      context {
        let q=query(<usu-doc-end>)
        if q.len()>0{align(right,[(#q.first().location().page() pages)])}
      }
      fresh()
    }
    if has(s("public-abstract")){
      major([Public Abstract],after:pitch)
      align(center,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        if has(title){pyramid(title);v(fs)}
        if has(person){person}
      })
      v(pitch)
      s("public-abstract")
      fresh()
    }
    for (k,h) in (("dedication",[Dedication]),("frontispiece",[Frontispiece]),("acknowledgements",[Acknowledgments]),("preface",[Preface])){
      if has(s(k)) and (not k in ("dedication","acknowledgements") or named){
        major(h,after:pitch)
        s(k)
        if k=="acknowledgements" and has(person){align(right,person)}
        fresh()
      }
    }
    let listing(target,lists:false)={
      set par(first-line-indent:0pt,leading:small,spacing:small)
      let previous=state("usu-toc-level",0)
      show outline.entry:e=>context{
        let gap=if lists{lead}else if e.level==1 or previous.get()!=e.level{lead}else{small}
        if not lists{previous.update(e.level)}
        let k=if e.element.func()==heading{e.element.supplement}else{none}
        let pref=if k==[Chapter]{[Chapter #e.prefix()]}else if k==[Appendix] and e.element.numbering!=none{[Appendix #e.prefix().]}else if k==[Appendix]{[Appendix]}else if lists{[#e.prefix().]}else{e.prefix()}
        let words=e.body()
        block(above:gap,below:0pt,link(e.element.location(),e.indented(pref,[#words #box(width:1fr,repeat([.],gap:.12em)) #e.page()])))
      }
      align(right,[Page])
      v(fs)
      outline(title:none,target:target,indent:.5in)
    }
    if body.any(x=>lev(x)>0) or ("abstract","public-abstract","dedication","acknowledgements","preface","bibliography","appendix").any(k=>has(s(k))){
      major([Contents],listed:false,after:lead)
      listing(heading.where(outlined:true))
      fresh()
    }
    context{
      if query(figure.where(kind:table,outlined:true)).len()>0{
        major([List Of Tables])
        listing(figure.where(kind:table,outlined:true),lists:true)
        fresh()
      }
      if query(figure.where(kind:image,outlined:true)).len()>0{
        major([List Of Figures])
        listing(figure.where(kind:image,outlined:true),lists:true)
        fresh()
      }
    }
    if has(s("abbreviations")){major([List Of Symbols]);s("abbreviations");fresh()}
    if body.len()>0 or ("bibliography","appendix","endnotes","vita").any(k=>has(s(k))){
      set page(numbering:"1",header:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:none,outlined:true,supplement:[Section])
      show heading:set block(above:pitch,below:lead,sticky:true)
      show heading:set text(size:fs,weight:"regular")
      show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
      show heading.where(level:1):h=>block(width:100%,above:0pt,below:pitch,sticky:true,align(center,[
        CHAPTER #numbering("I",counter(heading).at(h.location()).first())
        #linebreak()
        #upper(h.body)
      ]))
      show heading.where(level:2):set align(center)
      show heading.where(level:2):set text(weight:"bold")
      show heading.where(level:3):set text(weight:"bold")
      show figure:set block(above:pitch,below:pitch)
      set figure(numbering:"1",gap:8pt)
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,[
        #c.supplement #c.counter.display(c.numbering). #c.body
      ]))
      set table(align:left+top,inset:(x:5pt,y:4pt),stroke:.5pt)
      show table.cell:set par(first-line-indent:0pt,leading:small,spacing:small)
      show footnote.entry:set par(first-line-indent:0pt,leading:small,spacing:small)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      show quote.where(block:true):set par(first-line-indent:0pt,leading:small,spacing:small)
      counter(heading).update(0)
      for item in body{
        if lev(item)==1{
          fresh()
          set heading(numbering:"I",supplement:[Chapter])
          item
        }else{item}
      }
      if has(s("bibliography")){
        fresh()
        major([References],after:lead)
        render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        counter(heading).update(0)
        let app=seq(s("appendix"))
        let count=app.filter(i=>lev(i)==1).len()
        if count>1{
          v(1fr)
          major([Appendices],after:0pt)
          v(1fr)
          fresh()
        }
        if count==0{
          v(1fr)
          major([Appendix],after:0pt)
          v(1fr)
          fresh()
        }
        for item in app{
          if lev(item)==1{
            fresh()
            if count==1{
              set heading(numbering:none,supplement:[Appendix])
              show heading.where(level:1):h=>block(width:100%,align(center,[APPENDIX #linebreak() #h.body]))
              v(1fr)
              item
              v(1fr)
              fresh()
            }else{
              set heading(numbering:"A",supplement:[Appendix])
              show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
                Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body
              ]))
              item
            }
          }else{item}
        }
      }
      if has(s("endnotes")){fresh();major([Notes]);s("endnotes")}
      if has(s("vita")){
        fresh()
        major([Curriculum Vitae],after:small)
        if has(person){align(center,person)}
        v(fs)
        set par(leading:small,spacing:small)
        s("vita")
      }
    }
    [#metadata(none)<usu-doc-end>]
  }
}
