#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if has(x){x}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctor{"DISSERTATION"}else{"THESIS"}
  let chair=if named{get("chair")}else{""}
  let cochair=if named{get("cochair")}else{""}
  let members=if named{get("members").split(regex(";\\s*")).filter(has)}else{()}
  let committee=()
  if has(chair){committee.push([#chair, #if has(cochair){[Co-Chair]}else{[Chair]}])}
  if has(cochair){committee.push([#cochair, Co-Chair])}
  committee+=members
  let choice=get("font_size",default:"auto")
  let size=if choice=="auto"{if committee.len()>4{10pt}else{12pt}}else{int(choice)*1pt}
  let leading=size*1.44
  let single=size*.22
  let b=slots.at("bibliography",default:[])
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let any-content=("abstract","dedication","acknowledgements","preface","abbreviations","symbols","glossary","introduction","body","conclusion","endnotes","appendix").any(present) or bib
  let jump()=pagebreak(weak:true)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,weight:"regular",fill:black,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  let folio(style)=context align(center,counter(page).display(style))
  let coverline(c)=block(width:100%,above:0pt,below:0pt,c)
  set page(paper:"us-letter",margin:1in,numbering:"i",footer:folio("i"),footer-descent:8pt)
  align(center,{
    set par(leading:single,spacing:single,first-line-indent:0pt,justify:false)
    if has(meta.title){coverline(meta.title)}
    if has(author){
      v(leading)
      coverline([By])
      v(leading)
      coverline(upper(author))
      v(single)
    }else{v(leading)}
    coverline(kind)
    v(leading)
    coverline([Submitted in partial satisfaction of the requirements for the degree of])
    if has(get("degree")){v(leading);coverline(upper(get("degree")))}
    if has(get("program")){
      v(leading)
      coverline([in])
      v(leading)
      coverline(get("program"))
    }
    v(leading)
    coverline([in the])
    v(leading)
    coverline([OFFICE OF GRADUATE STUDIES])
    v(leading)
    coverline([of the])
    v(leading)
    coverline([UNIVERSITY OF CALIFORNIA])
    v(leading)
    coverline([DAVIS])
    if committee.len()>0{
      v(leading)
      coverline([Approved:])
      for m in committee{
        v(2.66*size)
        line(length:4in,stroke:.7pt+black)
        coverline(m)
      }
      v(leading)
      coverline([Committee in Charge])
    }
    if has(get("year")){v(leading);coverline(get("year"))}
  })
  if any-content or (get("copyright",default:"no")=="yes" and named and has(author)){
    jump()
    if get("copyright",default:"no")=="yes" and named and has(author){
      page(paper:"us-letter",margin:1in,numbering:none,footer:none,align(center+horizon,[
        Copyright © #get("year") by #author
      ]))
      counter(page).update(2)
      jump()
    }
    show heading:set text(size:size,weight:"bold")
    show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,align(if it.level==1{center}else{left},it))
    let title(x,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,x)
    let front(k,x,listed:true)=if present(k){title(x,listed:listed);src(k);jump()}
    let lists(sel)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      outline(title:none,target:sel,depth:4,indent:24pt)
    }
    let list(x,sel)=context if query(sel).len()>0{
      title(x)
      lists(sel)
      jump()
    }
    if named{front("dedication",[Dedication]);front("acknowledgements",[Acknowledgements]);front("preface",[Preface])}
    front("abstract",[Abstract])
    if ("body","introduction","conclusion","appendix").any(present) or bib{
      title([Table of Contents])
      lists(heading.where(outlined:true))
      jump()
    }
    list([List of Figures],figure.where(kind:image,outlined:true))
    list([List of Tables],figure.where(kind:table,outlined:true))
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    front("glossary",[Glossary])
    if ("body","introduction","conclusion","appendix","endnotes").any(present) or bib{
      set page(numbering:"1",footer:folio("1"),footer-descent:8pt)
      counter(page).update(1)
      jump()
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show quote.where(block:true):it=>pad(left:36pt,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      })
      show footnote.entry:it=>{
        set text(size:calc.max(10pt,.85*size))
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }
      let chapter-fig=get("figure_numbering",default:"continuous")=="chapter"
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:2):set heading(supplement:[Section])
      show heading.where(level:3):set heading(supplement:[Section])
      show heading.where(level:4):set heading(supplement:[Section])
      show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
      show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#calc.max(1,counter(heading).get().first()).#n]}else{"1"})
      set math.equation(numbering:if chapter-fig{n=>[(#calc.max(1,counter(heading).get().first()).#n)]}else{"(1)"})
      show heading.where(level:1):it=>{
        if it.numbering!=none and chapter-fig{
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
        }
        it
      }
      counter(heading).update(0)
      if present("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
        src("introduction")
        jump()
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        jump()
        if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
        src("conclusion")
      }
      if present("endnotes"){jump();title([Endnotes],listed:true);src("endnotes")}
      if bib{
        jump()
        title([References],listed:true)
        render-bib(b,size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(supplement:[Appendix])
        show figure.where(kind:table):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
        show figure.where(kind:image):set figure(numbering:if chapter-fig{n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{"1"})
        set math.equation(numbering:if chapter-fig{n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)]}else{"(1)"})
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }
}
