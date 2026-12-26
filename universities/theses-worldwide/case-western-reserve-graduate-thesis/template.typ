#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let filled(x)=x not in (none,"",[],[ ])
  let get(key,default:"")={
    let v=meta.at(key,default:default)
    if filled(v){v}else{default}
  }
  let slot(key)=slots.at(key,default:[])
  let has(key)=filled(slot(key))
  let parts(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let named=not meta.is_blind
  let author=names.join(", ")
  let doctoral=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctoral{"dissertation"}else{"thesis"}
  let degree=get("degree",default:if doctoral{"Doctor of Philosophy"}else{"Master of Science"})
  let award=get("graduation_date")
  let year=award.match(regex("[0-9]{4}"))
  let claim=named and filled(author) and get("copyright",default:"no")=="yes"
  let dedication=named and has("dedication")
  let members=get("members").split(regex("\\s*[;\\n]+\\s*")).filter(filled)
  let bib-content=slot("bibliography")
  let bib=filled(bib-content) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or bib
  let full=main or ("abstract","dedication","preface","acknowledgements","abbreviations","symbols","glossary").any(has)
  let gap=15.6pt
  let line-height=27.6pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let pos=get("folio_position",default:"bottom-center")
  let folio(f)=context align(if pos=="bottom-center"{center}else{right},counter(page).display(f))
  let header(f)=if pos=="top-right"{folio(f)}else{none}
  let footer(f)=if pos!="top-right"{folio(f)}else{none}
  let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:if get("body_font",default:"serif")=="sans"{latin-sans}else{latin-serif},size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:gap,spacing:gap,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:(left:1.5in,right:1.5in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  {
    set text(font:latin-sans,size:14pt)
    set par(leading:18.2pt,spacing:18.2pt,first-line-indent:0pt)
    align(center,{
      if filled(meta.title){
        set par(leading:20.8pt,spacing:20.8pt)
        text(size:16pt,weight:"bold",upper(meta.title))
      }
      if full or filled(get("degree")) or filled(get("department")){
        v(1fr)
        if filled(author){strong(text(size:16pt,[by]));v(38pt);strong(text(size:16pt,upper(author)))}
        v(1.4fr)
        [Submitted in partial fulfillment of the requirements for the\ degree of #degree]
        v(1.3fr)
        if filled(get("department")){get("department")}
        v(1.3fr)
        strong([CASE WESTERN RESERVE UNIVERSITY])
        v(1.3fr)
        if filled(award){award}
        v(26pt)
      }else{
        if filled(author){v(line-height);upper(author)}
        v(line-height)
        [CASE WESTERN RESERVE UNIVERSITY]
      }
    })
  }
  if full{
    next()
    {
      set text(font:latin-sans,size:12pt)
      set par(leading:14.4pt,spacing:14.4pt,first-line-indent:0pt)
      align(center,{
        strong([CASE WESTERN RESERVE UNIVERSITY\ SCHOOL OF GRADUATE STUDIES])
        v(18pt)
        [We hereby approve the #kind of]
        if filled(author){parbreak();strong(author)}
        v(18pt)
        [candidate for the degree of #strong(degree) \*.]
        let role-gap()=if members.len()>=2{v(1fr)}else{v(18pt)}
        if named and (filled(get("chair")) or members.len()>0){
          if filled(get("chair")){
            role-gap()
            [Committee Chair]
            parbreak()
            strong(get("chair"))
          }
          for member in members{
            role-gap()
            [Committee Member]
            parbreak()
            strong(member)
          }
        }
        if filled(get("defense_date")){
          role-gap()
          [Date of Defense]
          parbreak()
          strong(get("defense_date"))
        }
        role-gap()
        text(font:latin-serif,size:11pt,[
          \*We also certify that written approval has been obtained\
          for any proprietary material contained therein.
        ])
        if members.len()>=2{v(42pt)}
      })
    }
    if claim{
      next()
      align(center+horizon,{
        set par(first-line-indent:0pt)
        if year!=none{[© #year.text];parbreak()}
        author
        parbreak()
        [All Rights Reserved]
      })
    }
    if dedication{
      next()
      align(center+horizon,{
        set par(first-line-indent:0pt)
        slot("dedication")
      })
    }
    next()
    set page(margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:"i",header:header("i"),footer:footer("i"),header-ascent:18pt,footer-descent:18pt)
    counter(page).update(3+int(claim)+int(dedication))
    next()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,{
      set par(first-line-indent:0pt)
      it
    }))
    let list(sel)={
      set par(leading:gap,spacing:gap,first-line-indent:0pt)
      show outline.entry:set block(above:gap)
      show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let unit=if it.element.supplement==[Appendix]{[Appendix]}else{[Chapter]}
        link(it.element.location(),it.indented([#unit #numbering(it.element.numbering,..counter(heading).at(it.element.location())):],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
      }else{it}
      outline(title:none,target:sel,depth:5,indent:18pt)
    }
    if main{title([Table of Contents],listed:false);list(heading.where(outlined:true));next()}
    let figures(c,sel)=context if query(sel).len()>0{title(c);list(sel);next()}
    figures([List of Tables],figure.where(kind:table,outlined:true))
    figures([List of Figures],figure.where(kind:image,outlined:true))
    let front(key,c)=if has(key){title(c);slot(key);next()}
    front("preface",[Preface])
    if named{front("acknowledgements",[Acknowledgements])}
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    front("glossary",[Glossary])
    if has("abstract"){
      {
        set text(font:latin-sans,size:16pt)
        show heading:set text(size:16pt,weight:"regular")
        set par(first-line-indent:0pt,leading:20.8pt,spacing:20.8pt)
        align(center,{
          if filled(meta.title){meta.title;parbreak();v(10pt)}
          heading(level:1,numbering:none)[Abstract]
          if filled(author){v(10pt);[by];parbreak();v(10pt);upper(author)}
          v(72pt)
        })
      }
      {
        set par(first-line-indent:0pt)
        slot("abstract")
      }
      next()
    }
    if main{
      set page(numbering:"1",header:header("1"),footer:footer("1"))
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:if it.level==1{gap}else{gap+12pt},below:gap,sticky:true,align(if it.level==1{center}else{left},{
        set par(first-line-indent:0pt)
        if it.numbering!=none{
          if it.level==1{[Chapter #context numbering(it.numbering,..counter(heading).at(it.location())): ]}
          else{context numbering(it.numbering,..counter(heading).at(it.location()));[ ]}
        }
        it.body
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:table):set figure(gap:5pt)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:gap,below:gap)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      let chapters(c)=for x in parts(c){if major(x){next()};x}
      if has("introduction"){
        if not parts(slot("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        next()
        if not parts(slot("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("endnotes"){next();title([Notes]);slot("endnotes")}
      if has("appendix"){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Section])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:gap,below:gap,sticky:true,align(center,[Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body]))
        if not parts(slot("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(slot("appendix"))
      }
      if bib{
        next();title([Bibliography])
        render-bib(bib-content,size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
      }
    }
  }
}
