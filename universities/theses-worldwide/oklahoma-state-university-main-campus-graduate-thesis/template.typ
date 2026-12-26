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
  let genre=m("degree_type",d:"Dissertation")
  let degree=m("degree",d:"Doctor of Philosophy")
  let date=m("date")
  let field=m("major")
  let advisor=if named{m("advisor")}else{""}
  let committee=if named{m("committee").split(regex(";\\s*")).filter(has)}else{()}
  let ba=if named{m("bachelor_info").split(regex("\\s*\\|\\s*")).filter(has)}else{()}
  let ma=if named and genre=="Dissertation"{m("master_info").split(regex("\\s*\\|\\s*")).filter(has)}else{()}
  let experience=if named{m("vita_experience").split(regex(";\\s*")).filter(has)}else{()}
  let memberships=if named{m("vita_memberships").split(regex(";\\s*")).filter(has)}else{()}
  let numbered=m("heading_style",d:"Unnumbered sections")=="Decimal sections"
  let by-chapter=m("figure_numbering",d:"By chapter")=="By chapter"
  let active=("acknowledgements","abstract","body","bibliography","appendix","vita").any(k=>has(s(k)))
  let cover-margin=(top:2in,bottom:2in,left:2.44in,right:2.06in)
  let body-margin=(top:1in,bottom:1in,left:1.5in,right:1in)
  let acknowledgement-margin=(top:2in,bottom:1in,left:1.5in,right:1in)
  let fresh()=pagebreak(weak:true)
  let folio(fmt)=context align(center,counter(page).display(fmt))
  let seq(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let level(x)=if x.func()==heading{x.fields().at("depth",default:1)}else{0}
  let caps(x)=if x.has("text"){upper(x.text)}else if x.has("children"){x.children.map(caps).join()}else if x.func()==emph{emph(caps(x.body))}else if x.func()==strong{strong(caps(x.body))}else{upper(x)}
  let make-head(x,num,sup,body)={
    let tag=x.at("label",default:none)
    let changed=heading(level:level(x),numbering:num,outlined:true,bookmarked:true,supplement:sup,body)
    if tag==none{changed}else{[#changed#tag]}
  }
  let chapter-num(..ns)={
    let v=ns.pos()
    if v.len()==1{numbering("I.",v.first())}else{numbering("1.1",..v)}
  }
  set document(title:if has(title){title}else{"Thesis"},author:if has(person){(person,)}else{()})
  set page(paper:"us-letter",margin:cover-margin,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  show link:set text(fill:black)
  let compact(x)={
    set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
    x
  }
  let prior-lines(items)=if items.len()>0{
    for (i,x) in items.enumerate(){if i>0{linebreak()};x}
  }
  align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if has(title){upper(title)}
    if has(person){
      v(1fr)
      [By]
      linebreak()
      person
    }
    if ba.len()>0{compact(prior-lines(ba))}
    if ma.len()>0{v(9pt);compact(prior-lines(ma))}
    v(1.4fr)
    compact({
      [Submitted to the Faculty of the]
      linebreak()
      [Graduate College of the]
      linebreak()
      [Oklahoma State University]
      linebreak()
      [in partial fulfillment of]
      linebreak()
      [the requirements for]
      linebreak()
      [the Degree of]
      linebreak()
      upper(degree)
      if has(date){linebreak();date}
    })
  })
  let major(x,list:false,kind:[Front matter])={
    set heading(numbering:none,outlined:list,bookmarked:true,supplement:kind)
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
    show heading:set block(above:0pt,below:27.6pt,sticky:true)
    align(center,heading(x))
  }
  if active{
    set page(margin:cover-margin,numbering:"i",footer:folio("i"),footer-descent:84pt)
    counter(page).update(2)
    fresh()
    align(center,{
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if has(title){upper(title)}
      v(2fr)
      [#genre Approved:]
      if has(advisor){
        v(18pt)
        advisor
        linebreak()
        [#genre Adviser]
      }
      for member in committee{v(18pt);member}
      v(2fr)
    })
    if named and has(s("acknowledgements")){
      set page(margin:acknowledgement-margin,footer:context{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:1.3pt,spacing:1.3pt)
        align(center,text(size:12pt,counter(page).display("i")))
        [Acknowledgements reflect the views of the author and are not endorsed by committee members or Oklahoma State University.]
      },footer-descent:0pt)
      fresh()
      major([ACKNOWLEDGEMENTS])
      s("acknowledgements")
    }
    set page(margin:body-margin,numbering:"i",footer:folio("i"),footer-descent:6pt)
    if has(s("abstract")){
      fresh()
      compact({
        if has(person){[Name: #upper(person)];v(12pt)}
        if has(date){[Date of Degree: #upper(date)];v(12pt)}
        if has(title){[Title of Study: #upper(title)];v(12pt)}
        if has(field){[Major Field: #upper(field)];v(12pt)}
        {set par(first-line-indent:0pt,spacing:8.4pt);[Abstract: #s("abstract")]}
      })
    }
    let contents(x,cols:false)={
      set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show outline.entry:it=>block(
        above:if it.level==1{12pt}else{4pt},
        below:2.4pt,
        link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
      )
      x
    }
    if seq(s("body")).any(x=>level(x)>0) or has(s("bibliography")) or has(s("appendix")){
      fresh()
      major([TABLE OF CONTENTS])
      compact([Chapter #h(1fr) Page])
      contents(outline(title:none,target:heading.where(outlined:true),indent:18pt))
    }
    context{
      for (kind,x,k) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
        if query(figure.where(kind:kind,outlined:true)).len()>0{
          fresh()
          major(x)
          compact([#k #h(1fr) Page])
          contents(outline(title:none,target:figure.where(kind:kind,outlined:true),indent:18pt))
        }
      }
    }
    if ("body","bibliography","appendix").any(k=>has(s(k))){
      set page(numbering:"1",footer:folio("1"))
      counter(page).update(1)
      fresh()
      set heading(numbering:chapter-num,outlined:true,supplement:[Section])
      show heading:set text(size:12pt,weight:"bold")
      show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      show heading:set block(above:29.4pt,below:15.6pt,sticky:true)
      show figure:set block(above:15.6pt,below:15.6pt)
      set figure(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{numbering("I.1",1,n)}else{numbering("1.1",c,n)}}}else{"1"},gap:7pt)
      set math.equation(numbering:if by-chapter{n=>{let c=counter(heading).get().first();if c==0{[(I.#n)]}else{[(#numbering("1.1",c,n))]}}}else{"(1)"})
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:top)
      show figure.caption:set align(left)
      show figure.caption:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      show figure.caption:set block(width:100%,sticky:true)
      show table.cell:set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      set table(align:left+top,inset:(x:5pt,y:4pt))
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
        if level(x)==1{
          fresh()
          if by-chapter{reset()}
          show heading.where(level:1):h=>block(width:100%,above:0pt,below:27.6pt,sticky:true,align(center,{
            set text(weight:"regular")
            [CHAPTER #numbering("I",counter(heading).at(h.location()).first())]
            v(27.6pt)
            h.body
          }))
          make-head(x,chapter-num,[Chapter],caps(x.body))
        }else if level(x)>1 and not numbered{
          make-head(x,none,[Section],x.body)
        }else{x}
      }
      if has(s("bibliography")){
        fresh()
        major(m("references_title",d:"REFERENCES"),list:true,kind:[End matter])
        render-bib(s("bibliography"),size:12pt,leading:2.4pt,entry-spacing:15.6pt,hanging-indent:.5in)
      }
      if has(s("appendix")){
        fresh()
        let app=seq(s("appendix"))
        let count=app.filter(x=>level(x)==1).len()
        counter(heading).update(0)
        let appendix-num(..ns)={
          let v=ns.pos()
          if v.len()==1{[APPENDIX #numbering("A",v.first()):]}else{numbering("A.1",..v)}
        }
        set heading(numbering:if count>1{appendix-num}else{none},supplement:[Appendix])
        set figure(numbering:if by-chapter{n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n)}else{"1"})
        set math.equation(numbering:if by-chapter{n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))]}else{"(1)"})
        if count==0{major([APPENDIX],list:true,kind:[Appendix]);if by-chapter{reset()}}
        for x in app{
          if level(x)==1{
            fresh()
            if by-chapter{reset()}
            show heading.where(level:1):h=>block(width:100%,above:0pt,below:27.6pt,sticky:true,align(center,h))
            make-head(x,if count>1{appendix-num}else{none},[Appendix],if count>1{caps(x.body)}else{[APPENDIX: #caps(x.body)]})
          }else if level(x)>1 and (count==1 or not numbered){make-head(x,none,[Appendix],x.body)}else{x}
        }
      }
    }
    if named and (has(s("vita")) or has(person)){
      set page(margin:acknowledgement-margin,numbering:none,footer:none)
      fresh()
      compact({
        align(center,{
          [VITA]
          v(12pt)
          if has(person){person}
          if has(degree){v(12pt);[Candidate for the Degree of];linebreak();degree}
        })
        v(12pt)
        if has(title){[#genre: #upper(title)];v(12pt)}
        if has(field){[Major Field: #field];v(12pt)}
        [Biographical:]
        pad(left:36pt,{
          if has(degree) and has(field) and has(date){
            [Education:]
            v(5pt)
            [Completed the requirements for the #degree in #field at Oklahoma State University, Stillwater, Oklahoma in #date.]
          }
          if ba.len()>0{v(5pt);ba.join(", ")}
          if ma.len()>0{v(5pt);ma.join(", ")}
          if experience.len()>0{
            v(12pt)
            [Experience:]
            for x in experience{linebreak();x}
          }
          if memberships.len()>0{
            v(12pt)
            [Professional Memberships:]
            for x in memberships{linebreak();x}
          }
          if has(s("vita")){v(12pt);set par(spacing:8.4pt);s("vita")}
        })
      })
    }
  }
}
