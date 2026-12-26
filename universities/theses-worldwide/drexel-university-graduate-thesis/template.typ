#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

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
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{""})
  let date=get("defense_date")
  let year=if has(date){date.split(" ").last()}else{""}
  let advisor=if named{get("advisor")}else{""}
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let full=("dedication","acknowledgements","abstract","introduction","body","conclusion","endnotes","appendix","abbreviations","symbols","glossary","biography").any(present) or bib
  let body-exists=("introduction","body","conclusion","endnotes","appendix","abbreviations","symbols","glossary","biography").any(present) or bib
  let jump()=pagebreak(weak:true)
  let margins=(left:1.5in,right:1in,top:1in,bottom:1in)
  let folio(f)=context align(right,counter(page).display(f))
  let single=1.8pt
  let leading=15.6pt
  let blank()=page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,[])
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:meta.at("lang",default:"en-US").split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  align(center,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    let linepart(c)=block(width:100%,above:0pt,below:0pt,c)
    v(80pt)
    if has(meta.title){linepart(strong(meta.title))}
    v(39.6pt)
    for c in ([A Thesis],[Submitted to the Faculty],[of],[Drexel University]){
      linepart(c)
      v(9.6pt)
    }
    if has(author){
      linepart([by])
      v(9.6pt)
      linepart(author)
      v(9.6pt)
    }
    for c in ([in partial fulfillment of the],[requirements for the degree],[of]){
      linepart(c)
      v(9.6pt)
    }
    if has(degree){linepart(degree);v(9.6pt)}
    if has(date){linepart(date)}
    if present("cover-logo"){
      v(1fr)
      {
        show image:set image(width:112pt,alt:"Drexel University")
        show figure:set figure(numbering:none,outlined:false)
        show figure:set block(above:0pt,below:0pt)
        show figure.caption:_=>none
        block(width:112pt,src("cover-logo"))
      }
    }
  })
  if full{
    jump()
    if get("copyright",default:"yes")=="blank"{
      blank()
    }else{
      page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,align(center+horizon,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        [© Copyright #year]
        v(12pt)
        if has(author){[#author. All Rights Reserved.]}else{[All Rights Reserved.]}
      }))
    }
    set page(numbering:"i",header:folio("i"),header-ascent:18pt,footer:none)
    counter(page).update(2)
    jump()
    show heading:set text(size:12pt,weight:"bold")
    show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:if it.body==[Abstract]{single}else{leading},sticky:true,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      align(if it.level==1{center}else{left},it)
    })
    let title(c,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    let front(k,c)=if present(k){title(c);src(k);jump()}
    if named{
      front("dedication",[Dedications])
      front("acknowledgements",[Acknowledgments])
    }
    let contents(sel,depth:5)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:depth,indent:24pt)
    }
    if body-exists or present("abstract"){
      title([Table of Contents])
      {
        show outline.entry.where(level:1):it=>link(it.element.location(),it.indented(it.prefix(),[#upper(it.body()) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
        contents(heading.where(outlined:true))
      }
      jump()
    }
    let list(c,sel)=context if query(sel).len()>0{
      title(c,listed:true)
      contents(sel)
      jump()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    if present("abstract"){
      // The abstract header is single-spaced; the school requests a four-line gap before the body.
      {
        show heading.where(numbering:none):set block(below:0pt)
        title([Abstract],listed:true)
        align(center,{
          set par(leading:single,spacing:single,first-line-indent:0pt)
          if has(meta.title){meta.title;parbreak()}
          if has(author){author;parbreak()}
          if has(advisor){advisor}
        })
      }
      v(27.6pt)
      src("abstract")
      jump()
    }
    if body-exists{
      blank()
      set page(numbering:"1",header:folio("1"),header-ascent:18pt,footer:none)
      counter(page).update(1)
      jump()
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:if it.numbering!=none and it.numbering!="1.1"{43.2pt}else{leading},sticky:true,align(center,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if it.numbering=="1.1"{
          context [CHAPTER #counter(heading).display(it.numbering): #upper(it.body)]
        }else{it}
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(gap:8pt)
      show figure:set block(above:29.4pt,below:29.4pt)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show footnote.entry:it=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }
      show quote.where(block:true):it=>pad(left:36pt,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      })
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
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
        title([List of References],listed:true)
        v(27.6pt)
        let manual=slots.at("bib_manual",default:none)
        if manual!=none{render-bib(manual,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)}
        let raw=slots.at("bib_entries",default:())
        let entries=if raw.any(e=>e.label!=none){raw}else{raw.sorted(key:e=>e.at("order",default:e.index))}
        for e in entries{
          block(breakable:false,above:leading,below:0pt,oni-bib-default(mode:"hanging",entries:(e,),hanging-indent:36pt,leading:single,entry-spacing:leading))
        }
      }
      if ("appendix","abbreviations","symbols","glossary").any(present){
        jump()
        counter(heading).update(0)
        set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())],supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        if present("appendix"){
          if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
          chapters(src("appendix"))
        }
        if present("abbreviations") or present("symbols"){
          jump()
          heading(level:1)[Nomenclature and Symbols]
          if present("abbreviations"){src("abbreviations")}
          if present("abbreviations") and present("symbols"){parbreak()}
          if present("symbols"){src("symbols")}
        }
        if present("glossary"){
          jump()
          heading(level:1)[Glossary]
          src("glossary")
        }
      }
      if doctor and named and present("biography"){
        jump()
        title([Vita],listed:true)
        v(27.6pt)
        src("biography")
      }
      jump()
      blank()
    }
  }
}
