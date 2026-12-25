#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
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
  let kind=if doctor{"dissertation"}else{"thesis"}
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let abbr=get("degree_abbr",default:if doctor{"Ph.D."}else{"M.S."})
  let date=get("approval_date")
  let year=if has(date){date.split(" ").last()}else{""}
  let advisor=if named{get("advisor")}else{""}
  let detail=if named{get("advisor_position")}else{""}
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix","biography").any(present) or bib
  let full=main or ("abstract","acknowledgements","dedication","abbreviations","symbols").any(present)
  let leading=15.6pt
  let single=1.8pt
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  let statement=[A #kind submitted in partial fulfillment of the requirements for the degree of #degree at Virginia Commonwealth University.]
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
  if full and named and has(author) and get("copyright",default:"yes")=="yes"{
    align(center+horizon,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      [© #author#if has(year){[ #year]}]
      parbreak()
      [#get("license",default:"All Rights Reserved")]
    })
    jump()
  }
  align(center,{
    set par(first-line-indent:0pt)
    v(56pt)
    if has(meta.title){strong(meta.title);parbreak()}
    v(leading)
    statement
    parbreak()
    v(leading)
    if has(author){[by];parbreak();author;parbreak()}
    if named and has(get("prior_degrees")){
      for d in get("prior_degrees").split(";"){if has(d){d;parbreak()}}
    }
    v(leading)
    if has(advisor){
      [Director: #advisor]
      if has(detail){parbreak();detail}
    }
    v(1fr)
    [Virginia Commonwealth University]
    parbreak()
    [Richmond, Virginia]
    if has(date){parbreak();date}
    v(60pt)
  })
  if full{
    set page(numbering:"i",footer:folio("i"),footer-descent:18pt)
    counter(page).update(2)
    jump()
    show heading:set text(size:12pt,weight:"bold")
    show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      align(if it.level==1{center}else{left},it)
    })
    let title(c,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    let front(k,c,listed:false)=if present(k){title(c,listed:listed);src(k);jump()}
    if named{
      front("dedication",[Dedication])
      front("acknowledgements",[Acknowledgment])
    }
    let contents(sel,depth:4)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:depth,indent:24pt)
    }
    if main or present("abstract"){
      title([Table of Contents])
      contents(heading.where(outlined:true))
      jump()
    }
    let list(c,sel)=context if query(sel).len()>0{
      title(c,listed:true)
      {
        show outline.entry:it=>link(it.element.location(),it.indented([#numbering(it.element.numbering,..it.element.counter.at(it.element.location())).],[
          #it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()
        ]))
        contents(sel)
      }
      jump()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    front("abbreviations",[List of Abbreviations],listed:true)
    front("symbols",[List of Symbols],listed:true)
    if present("abstract"){
      title([Abstract],listed:true)
      {
        set par(leading:single,spacing:single,first-line-indent:0pt)
        align(center,{
          if has(meta.title){upper(meta.title);parbreak()}
          if has(author){[By #author, #abbr];parbreak()}
        })
        v(leading)
        statement
        parbreak()
        [Virginia Commonwealth University#if has(year){[, #year]}.]
        if has(advisor){
          parbreak()
          [Major Director: #advisor#if has(detail){[, #detail]}]
        }
      }
      v(leading)
      src("abstract")
      jump()
    }
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:18pt)
      counter(page).update(1)
      jump()
      set heading(numbering:none)
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show footnote.entry:it=>{
        set text(size:10pt)
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }
      let chapters(c)=for x in seq(c){if major(x){jump()};x}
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
      if present("endnotes"){jump();title([Endnotes],listed:true);src("endnotes")}
      if bib{
        jump()
        title([References],listed:true)
        render-bib(b,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        let appendix-number(..n)={
          let a=n.pos()
          if a.len()==1{[Appendix #numbering("A",a.first()):]}else{numbering("A.1",..a)}
        }
        set heading(numbering:appendix-number,supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(numbering:none,supplement:[Section])
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
      if named and present("biography"){jump();title([Vita],listed:true);src("biography")}
    }
  }
}
