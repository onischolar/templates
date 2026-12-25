#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in (none,"",[],[ ])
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
  let kind=if doctor{"Dissertation"}else{"Thesis"}
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let date=get("diploma_date")
  let year=if has(date){date.split(" ").last()}else{""}
  let advisor=if named{get("advisor")}else{""}
  let committee=if named and has(get("committee")){get("committee").split(regex(";\\s*")).filter(has)}else{()}
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(present) or bib
  let full=main or ("abstract","dedication","acknowledgements","preface","abbreviations","symbols","illustrations").any(present)
  let numbered=get("heading_style",default:"apa")=="numeric"
  let leading=15.6pt
  let single=1.8pt
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1.4in),numbering:none,header:none,footer:none)
  {
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(center,{
      v(62pt)
      if has(meta.title){strong(upper(meta.title))}
      v(18pt)
      line(length:100%,stroke:.5pt)
      v(12pt)
      [A #kind]
      linebreak()
      [Submitted to]
      linebreak()
      [the Temple University Graduate Board]
      v(28pt)
      line(length:100%,stroke:.5pt)
      v(22pt)
      [In Partial Fulfillment]
      linebreak()
      [of the Requirements for the Degree]
      linebreak()
      upper(degree)
      v(18pt)
      line(length:100%,stroke:.5pt)
      v(18pt)
      if has(author){[by];linebreak();author}
      if has(date){linebreak();date}
    })
    if has(advisor) or committee.len()>0{
      v(52pt)
      align(left,{
        [Examining Committee Members:]
        v(single+12pt)
        if has(advisor){[ #advisor];parbreak()}
        for c in committee{c;parbreak()}
      })
    }
  }
  if full{
    set page(numbering:"i",footer:folio("i"),footer-descent:10.8pt)
    counter(page).update(2)
    jump()
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      it
    }))
    let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    let front(k,c)=if present(k){title(c);src(k);jump()}
    if named and has(author) and get("copyright",default:"yes")=="yes"{
      align(center+horizon,{
        set par(first-line-indent:0pt)
        [©]
        linebreak()
        [Copyright]
        if has(year){linebreak();year}
        linebreak()
        [by]
        linebreak()
        author
        linebreak()
        [All Rights Reserved]
      })
      jump()
    }
    if present("abstract"){
      title([ABSTRACT]);v(leading+12pt)
      {set par(first-line-indent:0pt);src("abstract")}
      jump()
    }
    if named and present("dedication"){
      {show heading:it=>[]; heading(level:1,numbering:none,outlined:true,bookmarked:true)[DEDICATION]}
      align(center+horizon,src("dedication"))
      jump()
    }
    if named{front("acknowledgements",[ACKNOWLEDGMENTS])}
    front("preface",[PREFACE])
    let contents(sel,depth:4)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:depth,indent:20pt)
    }
    if main{
      title([TABLE OF CONTENTS],listed:false)
      align(right)[Page]
      {
        show outline.entry:it=>{
          let h=it.element
          if h.level==1 and h.numbering!=none{
            let n=counter(heading).at(h.location())
            link(h.location(),it.indented([#numbering(h.numbering,..n).],[#upper(h.body) #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
          }else{it}
        }
        contents(heading.where(outlined:true))
      }
      jump()
    }
    let list(c,sel,label-name)=context if query(sel).len()>0{
      title(c)
      grid(columns:(1fr,auto),label-name,[Page])
      {
        show outline.entry:it=>link(it.element.location(),it.indented([#numbering(it.element.numbering,..it.element.counter.at(it.element.location())).],[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
        contents(sel)
      }
      jump()
    }
    list([LIST OF TABLES],figure.where(kind:table,outlined:true),[Table])
    list([LIST OF FIGURES],figure.where(kind:image,outlined:true),[Figure])
    front("illustrations",[LIST OF ILLUSTRATIONS])
    front("abbreviations",[LIST OF ABBREVIATIONS])
    front("symbols",[LIST OF SYMBOLS])
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:10.8pt)
      counter(page).update(1)
      jump()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Chapter])
      show heading.where(level:2):set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading.where(level:3):set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading.where(level:4):set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading.where(level:5):set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading.where(level:6):set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading:it=>{
        if it.level==1{
          block(width:100%,above:0pt,below:leading+27.6pt,sticky:true,align(center,{
            set par(leading:leading,spacing:leading,first-line-indent:0pt)
            if it.numbering!=none{[CHAPTER #context numbering(it.numbering,..counter(heading).at(it.location()))];linebreak()}
            upper(it.body)
          }))
        }else if not numbered and it.level>=5{
          if it.level==5{strong[#it.body. ]}else{strong(emph[#it.body. ])}
        }else{
          block(width:100%,above:leading,below:leading,sticky:true,align(if not numbered and it.level==2{center}else{left},{
            set par(leading:leading,spacing:leading,first-line-indent:0pt)
            if it.numbering!=none{context [#numbering(it.numbering,..counter(heading).at(it.location())) ]}
            if not numbered and it.level==4{emph(it.body)}else{it.body}
          }))
        }
      }
      set table(align:left+top)
      set figure(gap:8pt)
      show figure:set block(above:leading,below:leading)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(left,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show quote.where(block:true):set block(inset:(left:36pt,right:36pt))
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry:it=>block(above:leading,{
        set text(size:12pt)
        set par(leading:single,spacing:single,first-line-indent:(amount:36pt,all:true))
        it
      })
      let chapters(c)={
        let segments=seq(if numbered{c}else{oni-run-in-headings(c,levels:(5,6))})
        for x in segments{
          if major(x){jump()}
          x
        }
      }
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
      if present("endnotes"){jump();title([NOTES]);src("endnotes")}
      if bib{
        jump()
        title(if get("references_title",default:"references")=="references"{[REFERENCES]}else{[BIBLIOGRAPHY]})
        render-bib(b,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:2):set heading(numbering:if numbered{"A.1"}else{none},supplement:[Section])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading+27.6pt,sticky:true,align(center,{
          set par(leading:leading,spacing:leading,first-line-indent:0pt)
          [APPENDIX #context numbering(it.numbering,..counter(heading).at(it.location()))]
          linebreak()
          upper(it.body)
        }))
        if not seq(src("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(src("appendix"))
      }
    }
  }
}
