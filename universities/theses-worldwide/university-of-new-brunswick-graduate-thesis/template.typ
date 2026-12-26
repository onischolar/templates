#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let lang=meta.at("lang",default:"en-US").split("-").first()
  let french=lang=="fr"
  let chapter-name=if french{[Chapitre]}else{[Chapter]}
  let section-name=if french{[Section]}else{[Section]}
  let appendix-name=if french{[Annexe]}else{[Appendix]}
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[#(if french{[Tableau]}else{[Table]}) #counter(figure.where(kind:table)).display() #(if french{[(suite)]}else{[(continued)]})]))
  })
  let nonempty(x)=x not in (none,"",[],[ ])
  let field(k,default:"")={
    let x=meta.at(k,default:default)
    if nonempty(x){x}else{default}
  }
  let content(k)=slots.at(k,default:[])
  let present(k)=nonempty(content(k))
  let split(c)=if c.has("children"){c.children}else{(c,)}
  let levelone(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let named=not meta.is_blind
  let mode=field("degree_type",default:"masters")
  let doctor=mode=="doctoral"
  let kind=if doctor{"Dissertation"}else if mode=="report"{"Report"}else{"Thesis"}
  let degree=field("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let date=field("submission_date")
  let year=field("graduation_year")
  let gap=15.6pt
  let short=1.8pt
  let biblio=content("bibliography")
  let has-bib=nonempty(biblio) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix","glossary","biography").any(present) or has-bib
  let full=main or ("abstract","abstract-other","dedication","preface","acknowledgements","illustrations","list-appendices","symbols","abbreviations").any(present)
  let next()=pagebreak(weak:true)
  let heading-title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  let folio(style)=context align(if field("folio_position",default:"center")=="right"{right}else{center},counter(page).display(style))
  let parts(k)=field(k).split(regex(";\\s*")).filter(nonempty)
  let cover-row(label,values)=if values.len()>0{
    grid(columns:(108pt,1fr),align:(left+top,left+top),strong(label),{
      for (i,val) in values.enumerate(){
        if i>0{v(6pt)}
        val
        parbreak()
      }
    })
    v(9pt)
  }
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:("Times New Roman",) + latin-serif,size:12pt,lang:lang,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap+6pt,first-line-indent:0pt,justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,footer:none)
  if present("frontispiece"){
    content("frontispiece")
    next()
  }
  {
    set text(lang:"en")
    set par(leading:short,spacing:short,first-line-indent:0pt)
    align(center,{
      v(53pt)
      if nonempty(meta.title){text(size:16pt,weight:"bold",meta.title)}
      if nonempty(author){
        v(13pt);[by];v(12pt);author
      }
      if named and nonempty(field("previous_degrees")){
        v(12pt);field("previous_degrees")
      }
      if full or nonempty(field("degree")){
        v(38pt)
        [A #kind Submitted in Partial Fulfillment\ of the Requirements for the Degree of]
        v(12pt)
        strong(degree)
        if nonempty(field("gau")){v(12pt);[in the Graduate Academic Unit of #field("gau")]}
      }
    })
    if named and ("supervisor","board","external_examiner").any(k=>nonempty(field(k))){
      v(36pt)
      cover-row([Supervisor:],parts("supervisor"))
      cover-row([Examining Board:],parts("board"))
      if doctor{cover-row([External Examiner:],parts("external_examiner"))}
    }
    if full{
      v(1fr)
      align(center,[This #kind is accepted by the Dean of Graduate Studies])
      v(1fr)
    }else{v(26pt)}
    align(center,{
      smallcaps[The University of New Brunswick]
      if nonempty(date){v(12pt);date}
      if named and nonempty(author) and nonempty(year){v(12pt);[© #author, #year]}
      v(20pt)
    })
  }
  if full{
    set page(numbering:"i",footer:folio("i"),footer-descent:6pt)
    counter(page).update(2)
    next()
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:14pt)
    show heading:it=>block(width:100%,above:gap,below:if it.level==1{18pt}else{gap},sticky:true,align(if it.level==1{center}else{left},{
      set par(leading:gap,spacing:gap,first-line-indent:0pt)
      it
    }))
    let pre(k,label)=if present(k){heading-title(label);content(k);next()}
    pre("abstract",[Abstract])
    pre("abstract-other",field("other_abstract_title",default:"Abstract"))
    if named{
      pre("dedication",[Dedication])
      pre("preface",[Preface])
      pre("acknowledgements",[Acknowledgements])
    }
    let outline-list(sel)={
      set par(leading:short,spacing:short,first-line-indent:0pt)
      show outline.entry:set block(above:6pt)
      show outline.entry:it=>if it.element.func()==heading and it.element.body==[Curriculum Vitae]{
        link(it.element.location(),it.indented(it.prefix(),it.body()))
      }else{it}
      outline(title:none,target:sel,depth:5,indent:16pt)
    }
    if main{
      heading-title([Table of Contents])
      outline-list(heading.where(outlined:true))
      next()
    }
    let auto-list(label,sel)=context if query(sel).len()>0{
      heading-title(label)
      outline-list(sel)
      next()
    }
    auto-list([List of Tables],figure.where(kind:table,outlined:true))
    auto-list([List of Figures],figure.where(kind:image,outlined:true))
    pre("illustrations",[List of Illustrations])
    pre("list-appendices",[List of Appendices])
    if present("symbols") or present("abbreviations"){
      heading-title([List of Symbols, Nomenclature, or Abbreviations])
      if present("symbols"){content("symbols")}
      if present("abbreviations") and present("symbols"){parbreak()}
      if present("abbreviations"){content("abbreviations")}
      next()
    }
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:6pt)
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:section-name)
      show heading.where(level:1):set heading(supplement:chapter-name)
      show heading:it=>block(width:100%,above:gap,below:if it.level==1{18pt}else{gap},sticky:true,align(if it.level==1{center}else{left},{
        set par(leading:gap,spacing:gap,first-line-indent:0pt)
        if it.numbering!=none{
          if it.level==1{[#chapter-name ]}
          context numbering(it.numbering,..counter(heading).at(it.location()))
          if it.level==1{[: ]}else{[ ]}
        }
        it.body
      }))
      set table(align:left+top)
      set figure(gap:8pt)
      show figure:set block(above:gap,below:gap)
      show figure.where(kind:image):set figure.caption(position:top)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:it=>block(width:100%,sticky:true,align(left,{
        set par(leading:short,spacing:short,first-line-indent:0pt)
        it
      }))
      show table.cell:set par(leading:short,spacing:short,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:short,spacing:short,first-line-indent:0pt)
      show footnote.entry:set par(leading:short,spacing:short,first-line-indent:0pt)
      let chapters(c)=for x in split(c){
        if levelone(x){next()}
        x
      }
      if present("introduction"){
        if not split(content("introduction")).any(levelone){heading(level:1)[Introduction]}
        chapters(content("introduction"))
      }
      if present("body"){chapters(content("body"))}
      if present("conclusion"){
        next()
        if not split(content("conclusion")).any(levelone){heading(level:1)[Conclusion]}
        chapters(content("conclusion"))
      }
      if present("endnotes"){next();heading-title([Notes]);content("endnotes")}
      if has-bib{
        next();heading-title([Bibliography])
        render-bib(biblio,size:12pt,leading:short,entry-spacing:6pt,hanging-indent:36pt)
      }
      if present("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:appendix-name)
        show heading.where(level:1):set heading(supplement:appendix-name)
        show heading.where(level:2):set heading(supplement:section-name)
        show heading.where(level:1):it=>block(width:100%,above:gap,below:18pt,sticky:true,align(center,[
           #appendix-name #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
        ]))
        if not split(content("appendix")).any(levelone){heading(level:1)[Supplementary Material]}
        chapters(content("appendix"))
      }
      if present("glossary"){next();heading-title([Glossary]);content("glossary")}
      if named and present("biography"){
        set page(numbering:none,footer:none)
        next()
        heading-title([Curriculum Vitae])
        content("biography")
      }
    }
  }
}
