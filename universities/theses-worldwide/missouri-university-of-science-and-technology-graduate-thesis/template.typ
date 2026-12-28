#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).filter(has)}else{()}
  let author=if names.len()>0{names.join(", ")}else{[]}
  let doctoral=m("degree_type")=="dissertation"
  let kind=if doctoral{[DISSERTATION]}else{[THESIS]}
  let work=("abstract","acknowledgements","abbreviations","body","appendix","bibliography","vita").any(k=>has(s(k)))
  let next()=pagebreak(weak:true)
  let margins=(top:1.15in,left:1.5in,right:1in,bottom:1in)
  let front-title(t,outlined:true)=align(center,heading(level:1,numbering:none,outlined:outlined,t))
  let reset-figures()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
  }
  let header(n,body:false)=context if not body or (counter(page).get().first()!=1 and not query(<mst-appendix-title>).any(x=>x.location().page()==here().page())){align(right,counter(page).display(n))}
  let number-of(h)=numbering(h.numbering,..counter(heading).at(h.location()))
  show: oni-academic-defaults.with(continued:(none,[(cont.) #v(4pt)],[(cont.) #v(4pt)]),repeat-caption:true)
  show: oni-figures
  set document(title:if has(meta.title){meta.title}else{kind},author:names)
  set page(paper:"us-letter",margin:margins,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:0.5in,all:true),justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(above:0pt,below:36pt,sticky:true)
  show heading.where(level:2):set block(above:36pt,below:12pt,sticky:true)
  if work and m("flyleaves")=="yes"{pagebreak()}
  align(center,{
    set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
    if has(meta.title){par(upper(meta.title))}
    if names.len()>0{
      par([by])
      par(upper(author))
    }
    par([A #kind])
    par([Presented to the Graduate Faculty of the])
    par([MISSOURI UNIVERSITY OF SCIENCE AND TECHNOLOGY])
    par([In Partial Fulfillment of the Requirements for the Degree])
    if has(m("degree")){
      if doctoral{
        par(upper(m("degree")))
        if has(m("major")){par([in]);par(upper(m("major")))}
      }else{
        par(upper([#m("degree")#if has(m("major")){[ IN #m("major")]}]))
      }
    }
    if has(m("year")){par(m("year"))}
    if named and (has(m("advisor")) or has(m("committee"))){
      v(12pt)
      par([Approved by:])
      if has(m("advisor")){par(m("advisor"))}
      let committee=if has(m("committee")){m("committee").split(";").filter(has)}else{()}
      set par(leading:0pt,spacing:0pt)
      for member in committee{par(member)}
    }
  })
  if work{
    next()
    if named and names.len()>0 and has(m("year")) and m("copyright")=="yes"{
      align(center+bottom,{
        set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
        par([© #m("year")])
        par(author)
        par([All Rights Reserved])
      })
    }else{
      block(height:0pt,width:0pt)
    }
    set page(numbering:"i",number-align:top+right,header:header("i"),header-ascent:28.8pt,footer:none)
    counter(page).update(3)
    next()
    if has(s("abstract")){
      front-title([ABSTRACT])
      s("abstract")
      next()
    }
    if named and has(s("acknowledgements")){
      front-title([ACKNOWLEDGMENTS])
      s("acknowledgements")
      next()
    }
    let toc-entry(e)=link(e.element.location(),block(width:100%,breakable:false,above:12pt,below:0pt,e.indented(e.prefix(),[
      #if e.level<=2{upper(e.body())}else{e.body()} #box(width:1fr,repeat([.],gap:.12em)) #e.page()
    ])))
    context if query(heading.where(outlined:true)).len()>0{
      front-title([TABLE OF CONTENTS],outlined:false)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      align(right,[Page])
      show outline.entry:toc-entry
      outline(title:none,target:selector(heading.where(outlined:true)).before(<mst-main>),depth:1)
      v(12pt)
      [SECTION]
      outline(title:none,target:selector(heading.where(outlined:true)).after(<mst-main>).before(<mst-appendix-start>),depth:4,indent:0.2in)
      let app-target=selector(heading.where(level:1,outlined:true)).after(<mst-appendix-start>).before(<mst-appendix-end>)
      let app-count=query(app-target).len()
      if app-count>0{
        if app-count>1{v(12pt);[APPENDICES]}
        {
          show outline.entry:e=>link(e.element.location(),block(width:100%,breakable:false,above:12pt,below:0pt,[
            #if app-count==1{[APPENDIX]}else{[#numbering("A",counter(heading).at(e.element.location()).first()). #upper(e.body())]} #box(width:1fr,repeat([.],gap:.12em)) #e.page()
          ]))
          outline(title:none,target:app-target,depth:1)
        }
      }
      outline(title:none,target:selector(heading.where(outlined:true)).after(<mst-appendix-end>),depth:1)
      next()
    }
    context if query(selector(figure.where(kind:image,outlined:true)).before(<mst-appendix-start>)).len()>0{
      front-title([LIST OF ILLUSTRATIONS])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      align(right,[Page])
      outline(title:none,target:selector(figure.where(kind:image,outlined:true)).before(<mst-appendix-start>))
      next()
    }
    context if query(selector(figure.where(kind:table,outlined:true)).before(<mst-appendix-start>)).len()>0{
      front-title([LIST OF TABLES])
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt)
      align(right,[Page])
      outline(title:none,target:selector(figure.where(kind:table,outlined:true)).before(<mst-appendix-start>))
      next()
    }
    if has(s("abbreviations")){
      front-title([NOMENCLATURE])
      set par(first-line-indent:0pt)
      s("abbreviations")
      next()
    }
    set page(numbering:"1",number-align:top+right,header:header("1",body:true),header-ascent:28.8pt,footer:none)
    counter(page).update(1)
    next()
    [#metadata(none)<mst-main>]
    counter(heading).update(0)
    set heading(numbering:"1.1.",supplement:none)
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    set math.equation(numbering:"(1)")
    show figure:set block(above:12pt,below:24pt)
    show figure.caption:set text(size:12pt)
    show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show figure.caption:set align(center)
    set table(align:left+top,inset:4pt)
    show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    show footnote.entry:set text(size:12pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    if has(s("body")){
      show heading.where(level:1):h=>context{
        next()
        reset-figures()
        align(center,block(above:0pt,below:36pt,sticky:true,[
          #number-of(h) #upper(h.body)
        ]))
      }
      show heading.where(level:2):h=>context block(above:36pt,below:12pt,sticky:true,[
        #number-of(h) #upper(h.body)
      ])
      show heading.where(level:3):h=>context strong([#number-of(h) #h.body. ])
      show heading.where(level:4):h=>context strong([#number-of(h) #h.body. ])
      oni-run-in-headings(s("body"),levels:(3,4))
    }
    [#metadata(none)<mst-appendix-start>]
    if has(s("appendix")){
      context{
        let multi=query(selector(heading.where(level:1)).after(<mst-appendix-start>).before(<mst-appendix-end>)).len()>1
        counter(heading).update(0)
        set heading(numbering:(..n)=>if n.pos().len()==1{if multi{[APPENDIX #numbering("A",n.pos().first())]}else{[APPENDIX]}}else{numbering("A.1",..n.pos())},supplement:none)
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        show heading.where(level:1):h=>context{
          next()
          reset-figures()
          if multi{
            [#metadata(none)<mst-appendix-title>]
            align(center+horizon,{
              block(width:100%,[
                #number-of(h)
                #v(12pt)
                #upper(h.body)
              ])
            })
            next()
          }else{
            align(center,block(above:0pt,below:36pt,sticky:true,[
              APPENDIX
              #linebreak()
              #upper(h.body)
            ]))
          }
        }
        oni-run-in-headings(s("appendix"),levels:(3,4))
      }
    }
    [#metadata(none)<mst-appendix-end>]
    if has(s("bibliography")){
      next()
      front-title(m("refs_title"))
      show par.where(hanging-indent:2em):set block(breakable:false)
      render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:12pt,hanging-indent:0.5in)
    }
    if named and has(s("vita")){
      next()
      front-title([VITA])
      s("vita")
    }
    if m("flyleaves")=="yes"{
      next()
      set page(numbering:none,header:none,footer:none)
      block(height:0pt,width:0pt)
    }
  }
}
