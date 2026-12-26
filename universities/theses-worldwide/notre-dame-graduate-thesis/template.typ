#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let filled(x)=x not in (none,"",[],[ ])
  let get(key,default:"")={
    let v=meta.at(key,default:default)
    if filled(v){v}else{default}
  }
  let slot(key)=slots.at(key,default:[])
  let has(key)=filled(slot(key))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
  let award=get("submission_date")
  let year=award.match(regex("[0-9]{4}"))
  let primary=get("advisor")
  let secondary=get("co_advisor")
  let program=get("program")
  let bib-content=slot("bibliography")
  let bib=filled(bib-content) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","appendix").any(has) or bib
  let full=main or ("abstract","dedication","preface","acknowledgements","symbols","abbreviations").any(has)
  let db=15.6pt
  let line-height=27.6pt
  let sg=1.8pt
  let appendix-mode=state("notre-dame-appendix",false)
  let chapter-number(n)=if appendix-mode.get(){[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{[#calc.max(1,counter(heading).get().first()).#n]}
  show: oni-academic-defaults.with(table-align:left,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:5pt),align(center,[TABLE #chapter-number(counter(figure.where(kind:table)).get().first()) (contd.)]))
  })
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let font=get("body_font",default:"times")
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:if font=="calibri"{("Calibri",)+latin-sans}else if font=="garamond"{("Garamond",)+latin-serif}else{("Times New Roman",)+latin-serif},size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:true),justify:false)
  let footer(f)=context align(center,counter(page).display(f))
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  {
    set par(first-line-indent:0pt,leading:db,spacing:db)
    align(center,{
      if full or filled(program) or filled(award){
        v(1fr)
        if filled(meta.title){upper(meta.title);parbreak()}
        v(1.6fr)
        if doctoral{[A Dissertation]}else{[A Thesis]}
        parbreak()
        v(1.3fr)
        [Submitted to the Graduate School]
        parbreak()
        [of the University of Notre Dame]
        parbreak()
        [in Partial Fulfillment of the Requirements]
        parbreak()
        [for the Degree of]
        parbreak()
        v(1.3fr)
        degree
        parbreak()
        v(1.3fr)
        if filled(author){[by];parbreak();author;parbreak()}
        v(1.8fr)
        if not meta.is_blind and filled(primary){
          align(right,block(width:2.75in,align(center,{
            set par(leading:sg,spacing:sg,first-line-indent:0pt)
            line(length:100%,stroke:.5pt)
            parbreak()
            [#primary, #if filled(secondary){[Co-director]}else{[Director]}]
          })))
          if filled(secondary){
            v(16pt)
            align(right,block(width:2.75in,align(center,{
              set par(leading:sg,spacing:sg,first-line-indent:0pt)
              line(length:100%,stroke:.5pt)
              parbreak()
              [#secondary, Co-director]
            })))
          }
        }
        v(1.3fr)
        if filled(program){
          if program.starts-with("Graduate Program in "){program}else{[Graduate Program in #program]}
          parbreak()
        }
        [Notre Dame, Indiana]
        parbreak()
        if filled(award){award}
        v(1fr)
      }else{
        if filled(meta.title){upper(meta.title);parbreak()}
        if filled(author){author;parbreak()}
        [University of Notre Dame]
      }
    })
  }
  if full{
    next()
    if not meta.is_blind and filled(author) and get("copyright")=="yes"{
      align(center+horizon,{
        set par(first-line-indent:0pt)
        [© Copyright by]
        parbreak()
        upper(author)
        parbreak()
        get("copyright_year",default:if year==none{""}else{year.text})
        parbreak()
        [All rights reserved]
      })
      next()
    }
    if has("abstract"){
      set page(header:context if counter(page).get().first()>1{align(right,author)},header-ascent:12pt)
      counter(page).update(1)
      next()
      v(1in)
      align(center,{
        set par(first-line-indent:0pt)
        if filled(meta.title){upper(meta.title);parbreak()}
        [Abstract]
        if filled(author){parbreak();[by];parbreak();author}
      })
      v(15pt)
      slot("abstract")
      next()
    }
    set page(numbering:"i",header:none,footer:footer("i"),footer-descent:6pt)
    counter(page).update(2)
    next()
    show heading:set text(size:12pt,weight:"regular")
    show heading:it=>block(width:100%,above:db,below:db+8.4pt,sticky:true,align(center,{
      set par(first-line-indent:0pt)
      upper(it.body)
    }))
    let title(c,listed:true)={
      v(1in)
      heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    }
    if not meta.is_blind and has("dedication"){
      align(center+horizon,slot("dedication"))
      next()
    }
    let lists(sel,depth:5)={
      set par(first-line-indent:0pt,leading:sg,spacing:db)
      show outline.entry:set block(above:db)
      show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let unit=if it.element.supplement==[Appendix]{[Appendix]}else{[Chapter]}
        link(it.element.location(),it.indented([#unit #numbering(it.element.numbering,..counter(heading).at(it.element.location())):],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
      }else{it}
      outline(target:sel,title:none,depth:depth,indent:24pt)
    }
    if main{title([TABLE OF CONTENTS],listed:false);lists(heading.where(outlined:true));next()}
    let list-page(c,sel)=context if query(sel).len()>=5{
      title(c)
      lists(sel)
      next()
    }
    list-page([FIGURES],figure.where(kind:image,outlined:true))
    list-page([TABLES],figure.where(kind:table,outlined:true))
    let front(key,c)=if has(key){title(c);slot(key);next()}
    front("preface",[PREFACE])
    if not meta.is_blind{front("acknowledgements",[ACKNOWLEDGMENTS])}
    front("symbols",[LIST OF SYMBOLS])
    front("abbreviations",[LIST OF ABBREVIATIONS])
    if main{
      set page(numbering:"1",footer:footer("1"))
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,sticky:true,above:if it.level==1{db}else{db+line-height/2},below:if it.level==1{db+8.4pt}else{db},align(if it.level==1{center}else{left},{
        set par(first-line-indent:0pt)
        if it.numbering!=none{
          if it.level==1{
            [CHAPTER #context numbering(it.numbering,..counter(heading).at(it.location())):]
            parbreak()
          }else{
            context numbering(it.numbering,..counter(heading).at(it.location()))
            [ ]
          }
        }
        if it.level==1{upper(it.body)}else{it.body}
      }))
      show figure.where(kind:table):set figure(numbering:chapter-number)
      show figure.where(kind:image):set figure(numbering:chapter-number)
      set math.equation(numbering:n=>[(#chapter-number(n))])
      set table(align:left+top)
      show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:db+line-height/2,below:db+line-height/2)
      show: oni-figures.with(layout:p=>{
        set par(first-line-indent:0pt,leading:sg,spacing:sg)
        if p.above{
          p.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(center,{
            set par(leading:db,spacing:db,first-line-indent:0pt)
            if filled(p.number){upper(p.number);parbreak()}
            upper(p.title)
            if filled(p.translated){parbreak();p.translated}
          }))
          v(5pt)
          block(above:0pt,below:0pt,p.body)
        }else{
          block(above:0pt,below:0pt,p.body)
          v(5pt)
          block(width:100%,above:0pt,below:0pt,layout(size=>{
            let w=measure(p.body).width
            let width=if w>0pt{calc.min(w,size.width)}else{size.width}
            align(center,block(width:width,above:0pt,below:0pt,align(left,p.captions)))
          }))
        }
        if p.note!=none{
          block(width:100%,above:4pt,text(size:10pt,par(first-line-indent:36pt,p.note)))
        }
        p.footnotes
      })
      set footnote.entry(indent:36pt,gap:10pt,clearance:14pt,separator:line(length:1.5in,stroke:.5pt))
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:.75in,right:.75in),above:db,below:db)
      show quote.where(block:true):set par(leading:sg,spacing:sg,first-line-indent:0pt)
      let start()={
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        v(1in)
      }
      let body(c)=for x in seq(c){if major(x){start()};x}
      if has("introduction"){
        if not seq(slot("introduction")).any(major){start();heading(level:1)[Introduction]}
        body(slot("introduction"))
      }
      if has("body"){
        if not has("introduction") and not seq(slot("body")).any(major){start();counter(heading).update(1)}
        body(slot("body"))
      }
      if has("conclusion"){
        if not seq(slot("conclusion")).any(major){start();heading(level:1)[Conclusion]}
        body(slot("conclusion"))
      }
      let references()=if bib{
        start()
        let name=if get("references_title")=="references"{[LIST OF REFERENCES]}else if get("references_title")=="works"{[WORKS CITED]}else{[BIBLIOGRAPHY]}
        heading(level:1,numbering:none,name)
        render-bib(bib-content,size:12pt,leading:sg,entry-spacing:db,hanging-indent:36pt)
      }
      if get("bibliography_order")=="before"{references()}
      if has("appendix"){
        next()
        appendix-mode.update(true)
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Section])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:db,below:db+8.4pt,align(center,{
          set par(first-line-indent:0pt)
          [APPENDIX #context numbering(it.numbering,..counter(heading).at(it.location())):]
          parbreak()
          upper(it.body)
        }))
        if not seq(slot("appendix")).any(major){start();heading(level:1)[Supplementary material]}
        body(slot("appendix"))
      }
      if get("bibliography_order",default:"after")=="after"{
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:db,below:db+8.4pt,align(center,upper(it.body)))
        references()
      }
    }
  }
}
