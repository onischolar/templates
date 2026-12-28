#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let value(k,d:"")=meta.at(k,default:d)
  let filled(c)=c not in (none,"",[],[ ],())
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let doctoral=value("degree_type")!="masters"
  let degree=if filled(value("degree")){value("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Arts"}
  let abbrev=if filled(value("degree_abbr")){value("degree_abbr")}else if doctoral{"Ph.D."}else{"A.M."}
  let typ=if doctoral{"Dissertation"}else{"Thesis"}
  let date=(value("month"),value("year")).filter(filled).join(" ")
  let sz=int(value("body_size",d:"12"))*1pt
  let line-gap=sz*1.3
  let single-gap=sz*.15
  let baseline=sz+line-gap
  let initial=state("brown-page","i")
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let full=("abstract","vita","preface","acknowledgements","dedication","abbreviations","introduction","body","conclusion","appendix","bibliography").any(has)
  let has-body=("introduction","body","conclusion","appendix","bibliography").any(has)
  let next()=pagebreak(weak:true)
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:latin-serif,size:sz,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:line-gap,spacing:line-gap,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none,numbering:none)
  if value("document_part")=="abstract"{
    if filled(meta.title) or filled(author) or has("abstract"){
      {
        set par(leading:single-gap,spacing:single-gap,first-line-indent:0pt)
        [Abstract of “#meta.title”#if filled(author){[, by #author]}, #abbrev, Brown University#if filled(date){[, #date]}.]
      }
      v(baseline)
      if has("abstract"){slot("abstract")}
    }
  }else{
    {
      set par(first-line-indent:0pt)
      align(center,{
        if full or filled(author){
          v(66pt)
          if filled(meta.title){meta.title;parbreak()}
          v(1fr)
          if filled(author){
            if doctoral{[by]}else{[By]}
            linebreak()
            author
            for d in value("prior_degrees").split("\n").filter(filled){linebreak();d}
            parbreak()
          }
          v(1fr)
          {
            set par(leading:single-gap,spacing:single-gap)
            if doctoral{
              [A dissertation submitted in partial fulfillment of the]
              linebreak()
              [requirements for the Degree of #degree]
              linebreak()
              [in the Department of #value("department") at Brown University]
            }else{
              [Thesis]
              parbreak()
              v(baseline)
              [Submitted in partial fulfillment of the requirements for the]
              linebreak()
              [Degree of #degree in the Department of #value("department") at Brown University]
            }
          }
          v(1fr)
          if doctoral{[Providence, Rhode Island]}else{[PROVIDENCE, RHODE ISLAND]}
          linebreak()
          if filled(date){if doctoral{date}else{upper(date)}}
          v(if doctoral{55pt}else{68pt})
        }else if filled(meta.title){meta.title}
      })
    }
    if full{
      pagebreak()
      if doctoral{
        {
          set par(first-line-indent:0pt)
          v(148pt)
          if filled(author){align(center,[© Copyright #value("year") by #author])}
        }
        pagebreak()
      }
      set page(numbering:"i",footer:context align(center,counter(page).display(initial.get())),footer-descent:6pt)
      counter(page).update(if doctoral{3}else{2})
      next()
      {
        set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
        if not meta.is_blind and filled(author){
          v(12pt)
          align(center,[
            This #lower(typ) by #author is accepted in its present form
            #linebreak()
            by the Department of #value("department") as satisfying the
            #linebreak()
            #lower(typ) requirements for the degree of #degree.
          ])
          let signature(name,role)=block(width:100%,breakable:false,grid(columns:(112pt,1fr),column-gutter:42pt,align:left+top,
            pad(left:13pt,[Date#line(length:78pt,stroke:.45pt)]),
            {v(sz+1.8pt);line(length:100%,stroke:.45pt);v(2pt);if filled(name){[#name, #role]}else{role}}))
          v(if doctoral{79pt}else{139pt})
          signature(value("advisor"),"Advisor")
          if doctoral{
            let readers=value("readers").split("\n").filter(filled)
            if readers.len()>0{
              v(60pt)
              align(center,[Recommended to the Graduate Council])
              for r in readers{v(32pt);signature(r,"Reader")}
            }
            v(45pt)
          }else{v(1fr)}
          align(center,[Approved by the Graduate Council])
          v(if doctoral{20pt}else{62pt})
          signature(value("dean"),"Dean of the Graduate School")
          if not doctoral{v(102pt)}
        }
      }
      next()
      show heading:set text(size:sz,weight:"regular")
      show heading:set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
      show heading:set block(sticky:true,above:line-gap+sz/2,below:line-gap)
      show heading.where(level:1):set align(center)
      let front(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,supplement:none,c)
      for (key,title) in (("vita",if doctoral{[CURRICULUM VITAE]}else{[VITA]}),("preface",[PREFACE]),("acknowledgements",[ACKNOWLEDGMENTS]),("dedication",[DEDICATION])){
        if not meta.is_blind and has(key){
          front(title)
          slot(key)
          next()
        }
      }
      if has("abstract"){
        block(width:100%,above:8pt,below:8pt,{
          set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
          [The abstract is not included in this PDF. Select the separate Abstract output to create it.]
        })
      }
      let entry(it,c,prefix,indent:0pt)=block(width:100%,above:line-gap,below:single-gap,
        link(it.element.location(),pad(left:indent,grid(columns:(1fr,28pt),column-gutter:4pt,align:(left+top,right+bottom),[#prefix#c #box(width:1fr,repeat[.])],it.page()))))
      if has-body{
        front([TABLE OF CONTENTS],listed:false)
        {
          set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
          show outline.entry:it=>{
            let t=it.element
            let pref=if it.level==1 and t.supplement==[Chapter]{[CHAPTER #it.prefix(). ]}else if it.level==1 and t.supplement==[Appendix]{[APPENDIX#if t.numbering!=none{[ #it.prefix()]}: ]}else if it.level>1{[#it.prefix() ]}else{[]}
            entry(it,if it.level==1{upper(it.body())}else{it.body()},pref,indent:(it.level - 1)*18pt)
          }
          outline(title:none,target:heading.where(outlined:true),depth:4)
        }
        next()
      }
      let figures(c,selector)={
        front(c)
        set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
        show outline.entry:it=>entry(it,it.body(),[#it.prefix(). ])
        outline(title:none,target:selector)
        next()
      }
      context if query(figure.where(kind:table,outlined:true)).len()>0{figures([LIST OF TABLES],figure.where(kind:table,outlined:true))}
      context if query(figure.where(kind:image,outlined:true)).len()>0{figures([LIST OF ILLUSTRATIONS],figure.where(kind:image,outlined:true))}
      if has("abbreviations"){front([LIST OF ABBREVIATIONS]);slot("abbreviations");next()}
      if has-body{
        initial.update("1")
        set page(numbering:"1")
        counter(page).update(1)
        next()
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Section])
        show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:line-gap,sticky:true,{
          v(72pt-sz)
          align(center,[#if it.numbering!=none{[CHAPTER #context counter(heading).at(it.location()).first() #linebreak()]}#upper(it.body)])
        })
        show heading.where(level:2):set text(weight:"bold")
        show heading.where(level:3):set text(style:"italic",weight:"bold")
        show quote.where(block:true):set block(inset:(left:36pt,right:36pt),above:line-gap,below:line-gap)
        show quote.where(block:true):set par(leading:single-gap,spacing:single-gap,first-line-indent:0pt)
        set footnote.entry(indent:0pt,clearance:12pt,gap:line-gap)
        show footnote.entry:set text(size:sz)
        show footnote.entry:set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
        set table(align:left+top)
        show table.cell:set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
        set figure(numbering:"1",gap:6pt)
        set figure.caption(separator:[. ])
        set math.equation(numbering:"(1)")
        show figure.where(kind:image):set figure.caption(position:bottom)
        show figure.where(kind:table):set figure.caption(position:top)
        show figure:set block(above:line-gap,below:line-gap)
        show:oni-figures.with(layout:f=>{
          set par(first-line-indent:0pt,leading:single-gap,spacing:single-gap)
          if f.above{
            f.words
            block(width:100%,sticky:true,above:0pt,below:0pt,align(left,f.captions))
            v(4pt)
            f.body
          }else{
            f.body
            v(4pt)
            block(width:100%,align(center,f.captions))
          }
          if f.note!=none{block(width:100%,above:4pt,f.note)}
          f.footnotes
        })
        let started=state("brown-started",false)
        let begin()=context{
          if started.get(){next()}
          started.update(true)
        }
        let chunks(c)=for item in seq(c){if major(item){begin()};item}
        for (k,label) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
          if has(k){
            if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){begin();heading(level:1,label)}
            chunks(slot(k))
          }
        }
        if has("appendix"){
          next()
          started.update(false)
          counter(heading).update(0)
          let count=seq(slot("appendix")).filter(major).len()
          set heading(numbering:if count>1{"A.1"}else{none})
          show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
          show heading.where(level:1):it=>block(width:100%,above:0pt,below:line-gap,sticky:true,{
            v(72pt-sz)
            align(center,[APPENDIX#if count>1{[ #context counter(heading).display("A")]}#linebreak()#upper(it.body)])
          })
          if count==0{heading(level:1)[Supplementary material]}
          chunks(slot("appendix"))
          next()
        }
        if has("bibliography"){
          next()
          show heading.where(level:1):it=>block(width:100%,above:0pt,below:line-gap,sticky:true,{v(72pt-sz);align(center,it.body)})
          front([BIBLIOGRAPHY])
          render-bib(slot("bibliography"),size:sz,leading:single-gap,entry-spacing:line-gap,hanging-indent:36pt)
        }
      }
    }
  }
}
