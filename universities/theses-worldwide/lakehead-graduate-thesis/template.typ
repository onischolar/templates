#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:5pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let present(x)=x not in (none,"",[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if present(x){x}else{default}
  }
  let slot(k)=slots.at(k,default:[])
  let has(k)=present(slot(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let kind=if doctor{"dissertation"}else{"thesis"}
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let date=get("submission_date")
  let year=if present(date){date.split(" ").last()}else{""}
  let size=if get("body_size",default:"12")=="11"{11pt}else{12pt}
  let leading=size*if get("line_spacing",default:"2")=="2"{1.3}else{.725}
  let single=size*.15
  let roman=get("pagination",default:"roman")=="roman"
  let b=slot("bibliography")
  let bib=present(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let main=("introduction","body","conclusion","endnotes","appendix").any(has) or bib
  let full=main or ("abstract","dedication","acknowledgements","declaration","preface","abbreviations","symbols").any(has)
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  let heading-title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:latin-serif,size:size,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:1in,numbering:none,footer:none)
  {
    set par(leading:single,spacing:single,first-line-indent:0pt)
    align(center,{
      v(38pt)
      if present(meta.title){strong(meta.title)}
      if present(get("spine_title")){parbreak();[Spine title: #get("spine_title")]}
      if present(author){v(40pt);[by];parbreak();author}
      if full or present(get("degree")){
        v(40pt)
        [A #kind submitted in partial fulfillment of the requirements of the degree of]
        parbreak()
        strong(degree)
        v(26pt)
      }else if present(meta.title){v(24pt)}
      if present(get("department")){get("department");parbreak()}
      [Lakehead University]
      parbreak()
      [Thunder Bay, Ontario]
      if named and present(get("advisor")){v(18pt);[Supervisor: #get("advisor")]}
      if named and present(get("committee")){parbreak();[Committee: #get("committee")]}
      if present(date){v(20pt);date}
      if named and present(author){
        v(20pt)
        [© #author #year]
      }
    })
  }
  if full{
    let fmt=if roman{"i"}else{"1"}
    set page(numbering:fmt,footer:folio(fmt),footer-descent:14pt)
    counter(page).update(if roman{2}else{1})
    jump()
    show heading:set text(weight:"bold",size:size)
    show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,align(center,{
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      it
    }))
    let front(k,c)=if has(k){heading-title(c);slot(k);jump()}
    if named and not doctor{front("acknowledgements",[Acknowledgements])}
    front("abstract",[Abstract])
    if named and doctor{front("acknowledgements",[Acknowledgements])}
    if named{front("dedication",[Dedication]);front("declaration",[Declaration])}
    front("preface",[Preface])
    let toc(sel)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:2pt)
      outline(title:none,target:sel,depth:4,indent:18pt)
    }
    if main{
      heading-title([Table of Contents],listed:false)
      toc(heading.where(outlined:true))
      jump()
    }
    let list(c,sel)=context if query(sel).len()>0{
      heading-title(c)
      toc(sel)
      jump()
    }
    list([List of Tables],figure.where(kind:table,outlined:true))
    list([List of Figures],figure.where(kind:image,outlined:true))
    front("abbreviations",[List of Abbreviations])
    front("symbols",[List of Symbols])
    if main{
      set page(numbering:"1",footer:folio("1"),footer-descent:14pt)
      if roman{counter(page).update(1)}
      jump()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading:it=>block(width:100%,above:leading,below:leading,sticky:true,align(left,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        if it.numbering!=none{
          context numbering(it.numbering,..counter(heading).at(it.location()))
          [ ]
        }
        it.body
      }))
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
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      let chapters(c)=for x in seq(c){
        if major(x){jump()}
        x
      }
      if has("introduction"){
        if not seq(slot("introduction")).any(major){heading(level:1)[Introduction]}
        chapters(slot("introduction"))
      }
      if has("body"){chapters(slot("body"))}
      if has("conclusion"){
        jump()
        if not seq(slot("conclusion")).any(major){heading(level:1)[Conclusion]}
        chapters(slot("conclusion"))
      }
      if has("endnotes"){jump();heading-title([Notes]);slot("endnotes")}
      if bib{
        jump()
        heading-title([References])
        render-bib(b,size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(supplement:[Section])
        show heading.where(level:1):it=>block(width:100%,above:leading,below:leading,sticky:true,align(left,[
          Appendix #context numbering(it.numbering,..counter(heading).at(it.location())): #it.body
        ]))
        if not seq(slot("appendix")).any(major){heading(level:1)[Supplementary Material]}
        chapters(slot("appendix"))
      }
    }
  }
}
