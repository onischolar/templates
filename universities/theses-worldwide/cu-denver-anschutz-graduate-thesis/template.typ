#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display() cont’d]))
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
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let abbr=get("degree_abbr",default:if doctor{"PhD"}else{"MS"})
  let program=get("program")
  let date=get("conferral_date")
  let year=if has(date){date.split(" ").last()}else{""}
  let advisor=if named{get("advisor")}else{""}
  let chair=if named{get("chair")}else{""}
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let body-exists=("introduction","body","conclusion","endnotes","appendix").any(present) or bib
  let full=body-exists or ("abstract","dedication","acknowledgements","abbreviations").any(present)
  let leading=15.6pt
  let single=1.8pt
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(right,counter(page).display(f))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  align(center,{
    set par(first-line-indent:0pt)
    let linepart(c)=block(width:100%,above:0pt,below:leading,c)
    v(45pt)
    if has(meta.title){linepart(upper(meta.title))}
    if has(author){linepart([by]);linepart(upper(author))}
    if named and has(get("prior_degrees")){
      for d in get("prior_degrees").split(";"){if has(d){linepart(d)}}
    }
    v(1fr)
    for c in ([A thesis submitted to the],[Faculty of the Graduate School of the],[University of Colorado in partial fulfillment],[of the requirements for the degree of],degree,program,year){
      if has(c){linepart(c)}
    }
    v(45pt)
  })
  if full{
    set page(numbering:"i",footer:folio("i"),footer-descent:18pt)
    jump()
    counter(page).update(2)
    if named and get("copyright",default:"no")=="yes"{
      align(center+bottom,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        [© #year]
        parbreak()
        if has(author){upper(author);parbreak()}
        [ALL RIGHTS RESERVED]
        v(48pt)
      })
      jump()
    }
    align(center,{
      set par(first-line-indent:0pt)
      let linepart(c)=block(width:100%,above:0pt,below:leading,c)
      v(65pt)
      linepart([This thesis for the #degree degree by])
      if has(author){linepart(author)}
      linepart([has been approved for the])
      if has(program){linepart(program)}
      v(leading)
      linepart([by])
      v(70pt)
      if has(chair){linepart([#chair, Chair])}
      let separate=has(advisor) and advisor!=chair
      let last=get("advisor_on_committee",default:"yes")=="no"
      if separate and not last{linepart([#advisor, Advisor])}
      if named and has(get("members")){
        for a in get("members").split(";"){if has(a){linepart(a)}}
      }
      if separate and last{linepart([#advisor, Advisor])}
      if has(date){v(leading);align(right,[Date: #date])}
    })
    jump()
    show heading:set text(size:12pt,weight:"bold")
    show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
      set par(first-line-indent:0pt,leading:leading,spacing:leading)
      align(if it.level<=2{center}else{left},it)
    })
    let title(c,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    let front(k,c)=if present(k){title(c);src(k);jump()}
    if present("abstract"){
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if has(author){[#get("abstract_author",default:author) (#abbr#if has(program){[, #program]})];parbreak()}
        if has(meta.title){meta.title;parbreak()}
        v(12pt)
        if has(advisor){[Thesis directed by #get("advisor_title",default:"Professor") #advisor]}
      }
      title([ABSTRACT])
      src("abstract")
      if named and has(advisor){
        align(right,{
          set par(first-line-indent:0pt)
          [The form and content of this abstract are approved. I recommend its publication.]
          parbreak()
          [Approved: #advisor]
        })
      }
      jump()
    }
    if named{
      front("dedication",[DEDICATION])
      front("acknowledgements",[ACKNOWLEDGEMENTS])
    }
    let toc-entry(it)={
      let el=it.element
      if el.numbering=="A." and it.prefix()==[A.]{[APPENDIX];parbreak()}
      link(el.location(),it.indented(it.prefix(),[
        #if it.level==1{upper(it.body())}else{it.body()}
        #box(width:1fr,repeat([.],gap:.15em)) #it.page()
      ]))
    }
    let contents(sel,depth:4)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:depth,indent:18pt)
    }
    if body-exists or present("abstract"){
      title([TABLE OF CONTENTS])
      block(width:100%,{set par(first-line-indent:0pt);[CHAPTER]})
      {
        show outline.entry:toc-entry
        contents(heading.where(outlined:true))
      }
      jump()
    }
    let list(c,labelname,sel)=context if query(sel).len()>0{
      title(c)
      block(width:100%,{set par(first-line-indent:0pt);labelname})
      {
        show outline.entry:it=>link(it.element.location(),it.indented([#numbering(it.element.numbering,..it.element.counter.at(it.element.location())).],[
          #it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()
        ]))
        contents(sel)
      }
      jump()
    }
    list([LIST OF TABLES],[TABLE],figure.where(kind:table,outlined:true))
    list([LIST OF FIGURES],[FIGURE],figure.where(kind:image,outlined:true))
    front("abbreviations",[ABBREVIATIONS])
    if body-exists{
      set page(numbering:"1",footer:folio("1"),footer-descent:18pt)
      jump()
      counter(page).update(1)
      set heading(numbering:"I.",supplement:[Chapter])
      show heading.where(level:2):set heading(numbering:none,supplement:[Section])
      show heading.where(level:3):set heading(numbering:none,supplement:[Section])
      show heading.where(level:4):set heading(numbering:none,supplement:[Section])
      show heading.where(level:5):set heading(numbering:none,supplement:[Section])
      show heading.where(level:6):set heading(numbering:none,supplement:[Section])
      show heading.where(level:4):set text(weight:"regular",style:"italic")
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,{
        set par(first-line-indent:0pt,leading:leading,spacing:leading)
        if it.numbering=="I."{
          context [CHAPTER #numbering("I",counter(heading).get().first())]
          parbreak()
          upper(it.body)
        }else if it.numbering=="A."{
          context [APPENDIX #numbering("A",counter(heading).get().first())]
          parbreak()
          upper(it.body)
        }else{it}
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(numbering:"1",gap:8pt)
      set math.equation(numbering:"(1)")
      show figure:set block(above:leading,below:leading)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show footnote.entry:it=>{
        set text(size:10pt)
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
      counter(heading).update(0)
      if present("introduction"){
        if not seq(src("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(src("introduction"))
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        jump()
        if not seq(src("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(src("conclusion"))
      }
      if present("endnotes"){jump();title([ENDNOTES],listed:true);src("endnotes")}
      if bib{
        jump()
        title([REFERENCES],listed:true)
        let manual=slots.at("bib_manual",default:none)
        if manual!=none{render-bib(manual,size:12pt,leading:single,entry-spacing:leading,hanging-indent:0pt)}
        let raw=slots.at("bib_entries",default:())
        let entries=if raw.any(e=>e.label!=none){raw}else{raw.sorted(key:e=>e.at("order",default:e.index))}
        for e in entries{
          block(breakable:false,above:leading,below:0pt,oni-bib-default(mode:"hanging",entries:(e,),hanging-indent:0pt,leading:single,entry-spacing:leading))
        }
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:"A.",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }
}
