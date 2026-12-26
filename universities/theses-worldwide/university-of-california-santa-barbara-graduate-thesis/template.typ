#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let person=if named{m("authors",d:()).at(0,default:(:)).at("name",default:"")}else{""}
  let title=m("title")
  let kind=m("genre",d:"PhD dissertation")
  let master=kind=="Master’s thesis"
  let joint=kind=="Joint PhD (SDSU)"
  let dma=kind=="DMA supporting document"
  let genre=if master{"thesis"}else if dma{"supporting document"}else{"dissertation"}
  let dear=if master{"Thesis"}else if joint{"Dissertation"}else{genre}
  let degree=if master{m("master_degree",d:"Master of Arts")}else if dma{"Doctor of Musical Arts"}else{"Doctor of Philosophy"}
  let major=m("major")
  let year=m("conferral_year")
  let date=if has(year){m("conferral_month",d:"June")+" "+year}else{""}
  let chair=if named{m("chair")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let chair-name=chair.replace(regex(", (Committee )?Chair$"),"")
  let sign-date=m("signature_date")
  let typeface=if m("typeface",d:"serif")=="sans"{latin-sans}else{latin-serif}
  let style=m("heading_style",d:"I / A / 1")
  let by-chapter=m("figure_numbering",d:"Continuous")=="By chapter" and style!="Unnumbered"
  let active=("dedication","acknowledgements","vita","abstract","symbols","abbreviations","body","bibliography","endnotes","appendix").any(k=>has(s(k)))
  let margins=(top:1in,bottom:1in,left:1.25in,right:1in)
  let fresh()=pagebreak(weak:true)
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let level(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let numbers(..ns)={
    let v=ns.pos()
    if style=="Decimal"{numbering("1.1",..v)}else{
      numbering(if v.len()==1{"I."}else if v.len()==2{"A."}else if v.len()==3{"1."}else{"a."},v.last())
    }
  }
  let compact(x,lead:2.4pt,spacing:8.4pt)={
    set par(first-line-indent:0pt,leading:lead,spacing:spacing)
    x
  }
  set document(title:if has(title){title}else{"Thesis"},author:if has(person){(person,)}else{()})
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,footer-descent:6pt)
  set text(font:typeface,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:18pt,all:true),justify:false)
  show link:set text(fill:black)
  align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if joint{[SAN DIEGO STATE UNIVERSITY AND];linebreak()}
    [UNIVERSITY OF CALIFORNIA]
    linebreak()
    [Santa Barbara]
    v(1fr)
    if has(title){title}
    v(1fr)
    [A #dear submitted in partial satisfaction of the]
    linebreak()
    [requirements for the degree #degree]
    if has(major){linebreak();[in #major]}
    if has(person){v(.5fr);[by];v(.5fr);person}
    if has(chair) or committee.len()>0{
      v(.55fr)
      [Committee in charge:]
      if has(chair){linebreak();[#chair-name, Chair]}
      for c in committee{linebreak();c}
    }
    if has(date){v(.6fr);date}
    v(45pt)
  })
  let front(x,outlined:false,kind:[Front matter])={
    set heading(numbering:none,outlined:outlined,bookmarked:true,supplement:kind)
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    show heading:set block(above:0pt,below:15.6pt,sticky:true)
    align(center,heading(x))
  }
  if active{
    fresh()
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      align(center,if has(person){[The #genre of #person is approved.]}else{[Approval of the #genre]})
      let signing=committee.filter(c=>not lower(c).contains("in memoriam"))
      if has(chair) and not lower(chair).contains("in memoriam"){signing.push(chair)}
      if signing.len()>0{
        let gap=calc.min(52pt,410pt/calc.max(1,signing.len()) - 25pt)
        align(center,block(width:65%,{
          set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
          for (i,c) in signing.enumerate(){
            v(calc.max(15pt,gap))
            line(length:100%,stroke:.5pt)
            align(left,[
              #if c==chair{[#chair-name, Committee Chair]}else{c}
            ])
          }
        }))
      }
      if has(sign-date){v(58pt);align(center,sign-date)}
    }
    set page(numbering:"i",footer:folio("i"))
    counter(page).update(3)
    fresh()
    if named and m("copyright",d:false) and has(person){
      let y=m("copyright_year")
      align(bottom+center,{
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        if has(title){title;v(27.6pt)}
        if has(y) or has(year){[Copyright © #if has(y){y}else{year}]}
        linebreak()
        [by]
        linebreak()
        person
      })
      v(58pt)
      fresh()
    }
    for (k,x) in (("dedication",[DEDICATION]),("acknowledgements",[ACKNOWLEDGEMENTS])){
      if named and has(s(k)){
        front(x)
        compact(s(k))
        fresh()
      }
    }
    if named and not master and (has(s("vita")) or has(person)){
      front(if has(person){[VITA OF #upper(person)]}else{[VITA]})
      let vd=m("vita_date")
      if has(vd) or has(sign-date){align(center,compact(if has(vd){vd}else{sign-date}));v(10pt)}
      {
        set heading(numbering:none,outlined:false,bookmarked:false)
        show heading:set text(size:12pt,weight:"regular")
        show heading:set par(first-line-indent:0pt,leading:2.4pt,spacing:8.4pt)
        show heading:set block(above:8.4pt,below:2.4pt,sticky:true)
        compact(s("vita"))
      }
      fresh()
    }
    if has(s("abstract")){
      front([ABSTRACT])
      align(center,{
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        if has(title){title}
        if has(person){v(27.6pt);[by];v(27.6pt);person}
      })
      v(27.6pt)
      s("abstract")
      fresh()
    }
    let outline-style(x)={
      set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show outline.entry:it=>block(above:if it.level==1{18pt}else{10pt},below:2.4pt,
        link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()])))
      x
    }
    if m("contents",d:true) and (seq(s("body")).any(x=>level(x)>0) or ("bibliography","appendix","endnotes").any(k=>has(s(k)))){
      front([TABLE OF CONTENTS])
      outline-style(outline(title:none,target:heading.where(outlined:true),indent:18pt))
      fresh()
    }
    context if m("lists",d:true){
      for (k,x) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
        if query(figure.where(kind:k,outlined:true)).len()>0{
          front(x)
          outline-style(outline(title:none,target:figure.where(kind:k,outlined:true),indent:18pt))
          fresh()
        }
      }
    }
    for (k,x) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS])){
      if has(s(k)){front(x);compact(s(k));fresh()}
    }
    if ("body","endnotes","bibliography","appendix").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:if style=="Unnumbered"{none}else{numbers},outlined:true,supplement:[Section])
      show heading:set text(size:12pt,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      show heading:set block(above:29.4pt,below:15.6pt,sticky:true)
      show heading.where(level:1):set text(size:14pt)
      show heading.where(level:3):set text(weight:"regular")
      show figure:set block(above:15.6pt,below:15.6pt)
      set figure(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{numbering("I.1",1,n)}else{numbering("1.1",c,n)}}}else{"1"},gap:7pt)
      set math.equation(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{[(I.#n)]}else{[(#numbering("1.1",c,n))]}}}else{"(1)"})
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:top)
      show figure.caption:set align(left)
      show figure.caption:set text(size:12pt)
      show figure.caption:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show figure.caption:set block(width:100%,sticky:true)
      show table.cell:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      set table(align:left+top,inset:(x:5pt,y:4pt))
      set footnote.entry(gap:7pt)
      show footnote.entry:set text(size:12pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
      let reset()={
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      counter(heading).update(0)
      for x in seq(s("body")){
        if level(x)==1{fresh();if by-chapter{reset()};x}else{x}
      }
      let back-head(x,kind:[End matter])={
        set heading(numbering:none,outlined:true,supplement:kind)
        heading(x)
      }
      if has(s("endnotes")){
        fresh()
        back-head([Notes])
        compact(s("endnotes"))
      }
      if has(s("bibliography")){
        fresh()
        back-head([References])
        render-bib(s("bibliography"),size:12pt,leading:2.4pt,entry-spacing:15.6pt,hanging-indent:18pt)
      }
      if has(s("appendix")){
        fresh()
        let app=seq(s("appendix"))
        let count=app.filter(x=>level(x)==1).len()
        counter(heading).update(0)
        let appendix-num(..ns)={
          let v=ns.pos()
          if v.len()==1{[Appendix #numbering("A",v.first()):]}else{numbering("A.1",..v)}
        }
        set heading(numbering:if count>1{appendix-num}else{none},supplement:[Appendix])
        set figure(numbering:if by-chapter{n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n)}else{"1"})
        set math.equation(numbering:if by-chapter{n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))]}else{"(1)"})
        if count==0{back-head([Appendix],kind:[Appendix]);if by-chapter{reset()}}
        for x in app{
          if level(x)==1{
            fresh()
            if by-chapter{reset()}
            if count>1{x}else{
              let tag=x.at("label",default:none)
              let changed=heading(level:1,numbering:none,outlined:true,supplement:[Appendix],[Appendix: #x.body])
              if tag==none{changed}else{[#changed#tag]}
            }
          }else{x}
        }
      }
    }
  }
}
