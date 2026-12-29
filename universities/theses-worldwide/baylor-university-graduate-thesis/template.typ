#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let filled(x)=x not in (none,"",[],[ ])
  let get(k,default:"")={let x=meta.at(k,default:default);if filled(x){x}else{default}}
  let slot(k)=slots.at(k,default:[])
  let has(k)=filled(slot(k))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join(", ")
  let degree=get("degree_abbr",default:if get("degree_type")=="masters"{"M.S."}else{"Ph.D."})
  let advisor=if meta.is_blind{""}else{get("advisor")}
  let coadvisor=if meta.is_blind{""}else{get("co_advisor")}
  let main=("introduction","body","conclusion","epilogue","notes","appendix","index").any(has) or has("bibliography")
  let full=main or has("abstract") or ("preface","dedication","acknowledgements","abbreviations","symbols","glossary","attributions","epigraph").any(has)
  let db=15.6pt
  let sb=1.8pt
  let triple=29.4pt
  let weight=if get("social_work")=="bold"{"bold"}else{"regular"}
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let word(n)={
    let units=("Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen")
    let tens=("","","Twenty","Thirty","Forty","Fifty","Sixty","Seventy","Eighty","Ninety")
    if n < 20{units.at(n)}else if n < 100{tens.at(calc.floor(n/10))+if calc.rem(n,10)==0{""}else{"-"+units.at(calc.rem(n,10))}}else{str(n)}
  }
  let appendix-mode=state("baylor-appendix",false)
  let number(n)=if appendix-mode.get(){[#numbering("A",calc.max(1,counter(heading).get().first())).#n]}else{[#calc.max(1,counter(heading).get().first()).#n]}
  show: oni-academic-defaults.with(quote-inset: (left:.5in,right:.5in),table-align:center,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(center,[Table #number(counter(figure.where(kind:table)).get().first()) (continued)]))
  })
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,weight:"regular",lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:true),justify:false)
  let footer(f)=context align(center,counter(page).display(f))
  set page(paper:"us-letter",margin:(left:if get("margin")=="bound"{1.25in}else{1in},right:if get("margin")=="bound"{1.25in}else{1in},top:1in,bottom:1in),numbering:none,header:none,footer:none)
  let next()=pagebreak(weak:true)
  if full{
    {
      set par(first-line-indent:0pt)
      v(1.5in)
      align(center,{
        [ABSTRACT]
        if filled(meta.title){parbreak();v(db);block(above:0pt,below:0pt,{set par(leading:sb,spacing:sb);meta.title})}
        if filled(name){parbreak();v(db);[#name, #degree]}
        if filled(advisor){parbreak();[#if filled(coadvisor){[Co-mentor:]}else{[Mentor:]} #advisor]}
        if filled(coadvisor){parbreak();[Co-mentor: #coadvisor]}
      })
    }
    if has("abstract"){v(13.8pt);slot("abstract")}
    next()
    align(center+horizon,[Hold for Signature Page (leave this page as-is)])
    next()
    if not meta.is_blind{
      align(center+bottom,{
        set par(first-line-indent:0pt)
        if filled(name) or filled(get("copyright_year")){[Copyright © #get("copyright_year") by #name];parbreak()}
        [All rights reserved]
        v(12pt)
      })
    }
    next()
    set page(numbering:"i",footer:footer("i"),footer-descent:6pt)
    next()
    show heading:set text(weight:weight,size:12pt)
    show heading:it=>block(width:100%,sticky:true,above:db,below:triple,align(center,{
      set par(first-line-indent:0pt)
      upper(it.body)
    }))
    let front-title(c,listed:true)={v(.5in);heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)}
    let outline-list(sel,depth:5)={
      set par(first-line-indent:0pt,leading:sb,spacing:db)
      show outline.entry:set block(above:db)
            show outline.entry:it=>if it.element.func()==heading and it.element.level==1 and it.element.numbering!=none{
        let unit=if it.element.supplement==[Appendix]{[Appendix ]}else{[]}
        block(width:100%,above:triple,below:0pt,link(it.element.location(),{
          set par(leading:sb,spacing:sb,first-line-indent:0pt)
          [#upper([#unit#numbering(it.element.numbering,..counter(heading).at(it.element.location()))]) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]
          parbreak()
          block(inset:(left:12pt),above:0pt,below:0pt,[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()])
        }))
      }else{it}
      outline(target:sel,title:none,indent:24pt,depth:depth)
    }
    if main{front-title([TABLE OF CONTENTS],listed:false);outline-list(heading.where(outlined:true));next()}
    let listing(c,s)=context if query(s).len()>0{front-title(c);outline-list(s);next()}
    listing([LIST OF FIGURES],figure.where(kind:image,outlined:true))
    listing([LIST OF TABLES],figure.where(kind:table,outlined:true))
    let front(k,c,centered:false)=if has(k){front-title(c);if centered{align(center,slot(k))}else{slot(k)};next()}
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    front("glossary",[GLOSSARY])
    front("preface",[PREFACE])
    if not meta.is_blind{front("acknowledgements",[ACKNOWLEDGMENTS]);if has("dedication"){front-title([DEDICATION]);v(70.3pt);align(center,{set par(leading:sb,spacing:sb,first-line-indent:0pt);slot("dedication")});next()};front("attributions",[ATTRIBUTIONS])}
    front("epigraph",[EPIGRAPH],centered:true)
    if main{
      set page(numbering:"1",footer:footer("1"))
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:none,supplement:[Section])
      show heading.where(level:1):set heading(numbering:n=>[Chapter #word(n)],supplement:[Chapter])
      show heading:it=>if it.level>=4{
        [#emph([#it.body.])#h(.5em)]
      }else{
        block(width:100%,sticky:true,above:triple,below:triple,align(if it.level <= 2{center}else{left},{
          set par(first-line-indent:0pt)
          if it.level==1{
            if it.numbering!=none{context upper(numbering(it.numbering,..counter(heading).at(it.location())));parbreak();v(db)}
            block(above:0pt,below:0pt,{set par(leading:sb,spacing:sb);it.body})
          }else{emph(it.body)}
        }))
      }
      show figure.where(kind:table):set figure(numbering:number)
      show figure.where(kind:image):set figure(numbering:number)
      set math.equation(numbering:n=>[(#number(n))])
      set table(align:left+top)
      show table.cell:set text(size:10pt,weight:"regular")
      show table.cell:set par(leading:sb,spacing:sb,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:db,below:db)
      show: oni-figures.with(layout:p=>{
        set par(first-line-indent:0pt,leading:sb,spacing:sb)
        let caption=layout(size=>align(if p.above or measure(p.captions).width <= size.width{center}else{left},p.captions))
        if p.above{
          p.words
          block(width:100%,sticky:true,above:0pt,below:0pt,caption)
          p.body
        }else{
          p.body
          block(width:100%,above:0pt,below:0pt,caption)
        }
        if p.note!=none{block(width:100%,above:4pt,text(size:10pt,p.note))}
        p.footnotes
      })
      set footnote.entry(indent:36pt,gap:db,clearance:db,separator:line(length:1.5in,stroke:.5pt))
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set block(above:db,below:db)
      show quote.where(block:true):set par(leading:sb,spacing:sb,first-line-indent:0pt)
      let start()={next();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);counter(footnote).update(0);v(.5in)}
      let body(c)=for x in seq(oni-run-in-headings(c)){if major(x){start()};x}
      for (k,c) in (("introduction",[Introduction]),("body",[Body]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and k!="body"{start();heading(level:1,c)}
          if k=="body" and not has("introduction") and not seq(slot(k)).any(major){counter(heading).update(1)}
          body(slot(k))
        }
      }
      if has("epilogue"){start();heading(level:1,numbering:none)[EPILOGUE];slot("epilogue")}
      if has("notes"){start();heading(level:1,numbering:none)[NOTES];slot("notes")}
      if has("appendix"){
        next()
        let count=seq(slot("appendix")).filter(major).len()
        align(center+horizon,if count>1{[APPENDICES]}else{[APPENDIX]})
        next()
        appendix-mode.update(true)
        counter(heading).update(0)
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:db,below:triple,align(center,{
          set par(first-line-indent:0pt)
          if count>1{[APPENDIX #context numbering(it.numbering,..counter(heading).at(it.location()))];parbreak()}else{[APPENDIX];parbreak()}
          it.body
        }))
        if count==0{start();heading(level:1)[Supplementary material]}
        body(slot("appendix"))
      }
      if has("bibliography"){
        start()
        show heading.where(level:1):it=>block(width:100%,sticky:true,below:triple,align(center,it.body))
        heading(level:1,numbering:none,if get("references_title")=="references"{[REFERENCES]}else if get("references_title")=="works"{[WORKS CITED]}else{[BIBLIOGRAPHY]})
        render-bib(slot("bibliography"),size:12pt,leading:sb,entry-spacing:db,hanging-indent:36pt)
      }
      if has("index"){start();heading(level:1,numbering:none)[INDEX];slot("index")}
    }
  }else{
    align(center,{
      set par(first-line-indent:0pt)
      if filled(meta.title){meta.title;parbreak()}
      if filled(name){name;parbreak()}
      [Baylor University]
    })
  }
}
