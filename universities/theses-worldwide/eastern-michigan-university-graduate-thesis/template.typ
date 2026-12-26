#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let doctoral=field("degree_type")=="doctoral"
  let work=if doctoral{"Dissertation"}else{"Thesis"}
  let degree=if filled(field("degree")){field("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Science"}
  let left-margin=if field("binding")=="bound"{1.25in}else{1in}
  let size=12pt
  let db=15.6pt
  let sg=1.8pt
  let jump()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let has-body=("introduction","body","conclusion","bibliography","works-consulted","appendix","index","vita").any(has)
  let full=has-body or ("dedication","acknowledgements","abstract").any(has)
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:latin-serif,size:size,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:left-margin,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  align(center,{
    if filled(meta.title){meta.title}
    if full or filled(author){
      v(18pt)
      if filled(author){
        if not doctoral{[by];parbreak()}
        author
        parbreak()
      }
      work
      v(22pt)
      if filled(field("unit")){[Submitted to the #field("unit")];parbreak()}
      [Eastern Michigan University]
      parbreak()
      [in partial fulfillment of the requirements for the degree of]
      v(18pt)
      upper(degree)
      if filled(field("program")){
        parbreak()
        if not doctoral{[in];parbreak()}
        field("program")
      }
      if filled(field("concentration")){parbreak();field("concentration")}
      if not meta.is_blind and filled(field("committee")){
        v(22pt)
        [#work Committee:]
        for member in field("committee").split("\n").filter(filled){parbreak();member}
      }
      if filled(field("date")){v(22pt);field("date")}
      parbreak()
      [Ypsilanti, Michigan]
    }
  })
  if full{
    jump()
    set page(numbering:"i",header:context align(right,counter(page).display("i")),header-ascent:12pt)
    counter(page).update(2)
    jump()
    set par(leading:db,spacing:db,first-line-indent:(amount:36pt,all:true),justify:false)
    set heading(numbering:none,supplement:none)
    show heading:it=>block(width:100%,above:0pt,below:db,sticky:true,align(center,{
      set par(leading:db,spacing:db,first-line-indent:0pt)
      text(weight:"bold",it.body)
    }))
    let front(t,listed:true)=heading(level:1,numbering:none,supplement:none,outlined:listed,bookmarked:true,t)
    for (k,label) in (("dedication",[Dedication]),("acknowledgements",[Acknowledgements]),("abstract",[Abstract])){
      if has(k) and (not meta.is_blind or k=="abstract"){
        front(label)
        slot(k)
        jump()
      }
    }
    if has-body{
      front([Table of Contents],listed:false)
      {
        set par(leading:db,spacing:db,first-line-indent:0pt)
        show outline.entry:set text(size:size,weight:"regular",style:"normal")
        show outline.entry:set block(above:db,below:0pt)
        show outline.entry:it=>{
          let h=it.element
          let prefix=if h.supplement==[Chapter] and h.numbering!=none{[Chapter #it.prefix():]}else if h.supplement==[Appendix] and h.numbering!=none{[Appendix #it.prefix():]}else{it.prefix()}
          block(width:100%,above:db,below:0pt,link(h.location(),it.indented(prefix,[#it.body() #box(width:1fr,repeat([.],gap:.05em)) #it.page()])))
        }
        outline(title:none,target:heading.where(outlined:true),depth:if doctoral{4}else{3},indent:36pt)
      }
      jump()
    }
    let list-page(t,s)={
      front(t)
      set par(leading:db,spacing:db,first-line-indent:0pt)
      show outline.entry:set text(size:size,weight:"regular",style:"normal")
      show outline.entry:set block(above:db,below:0pt)
      outline(title:none,target:s)
      jump()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>=2{list-page([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>=2{list-page([List of Figures],figure.where(kind:image,outlined:true))}
    if has-body{
      set page(numbering:"1",header-ascent:12pt,header:context{
        if doctoral or counter(page).get().first()!=1{
          align(right,counter(page).display("1"))
        }
      })
      counter(page).update(1)
      jump()
      counter(heading).update(0)
      set heading(numbering:none,supplement:none)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading:it=>{
        if it.level==1{
          block(width:100%,above:0pt,below:db,sticky:true,align(center,{
            set par(leading:db,spacing:db,first-line-indent:0pt)
            strong(if it.numbering==none{it.body}else{[Chapter #context counter(heading).display("1"): #it.body]})
          }))
        }else if it.level in (if doctoral{(4,5)}else{(3,4,5)}){
          text(weight:if not doctoral and it.level==5{"regular"}else{"bold"},style:if (doctoral and it.level==5) or (not doctoral and it.level>=4){"italic"}else{"normal"},[#it.body. #h(.25em)])
        }else{
          block(width:100%,above:db+6pt,below:db,sticky:true,{
            set par(leading:db,spacing:db,first-line-indent:0pt)
            text(weight:"bold",style:if doctoral and it.level==3{"italic"}else{"normal"},it.body)
          })
        }
      }
      set table(align:left+top)
      show table.cell:set par(leading:sg,spacing:sg,first-line-indent:0pt)
      set figure(numbering:"1",gap:4pt)
      set figure.caption(separator:[. ])
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:if doctoral{top}else{bottom})
      show figure:set block(above:db,below:db)
      show:oni-figures.with(layout:f=>{
        set par(leading:db,spacing:db,first-line-indent:0pt)
        let cap=block(width:100%,sticky:true,above:0pt,below:0pt,align(left,{
          if f.above{
            if f.number!=none{text(weight:if doctoral{"bold"}else{"regular"},f.number);parbreak()}
            emph(f.title)
            if f.translated!=none{parbreak();f.translated}
          }else{
            if f.number!=none{emph(f.number);[. ]}
            f.title
            if f.translated!=none{parbreak();f.translated}
          }
        }))
        if f.above{
          f.words
          cap
          v(4pt)
          f.body
        }else{
          f.body
          v(4pt)
          cap
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:sg,spacing:sg,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:db,spacing:db,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:db,below:db)
      let started=state("emu-chapter",false)
      let chapter()=context{if started.get(){jump()};started.update(true)}
      let contents(c)=for x in seq(oni-run-in-headings(c,levels:if doctoral{(4,5)}else{(3,4,5)})){if major(x){chapter()};x}
      for (k,t) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,t)}
          contents(slot(k))
        }
      }
      if has("bibliography"){
        jump()
        front([References])
        render-bib(slot("bibliography"),size:size,leading:db,entry-spacing:db,hanging-indent:36pt)
      }
      if has("works-consulted"){jump();front([Bibliography]);slot("works-consulted")}
      if has("appendix"){
        jump()
        let count=seq(slot("appendix")).filter(major).len()
        if count>1{align(center+horizon,strong[APPENDICES]);jump()}
        started.update(false)
        counter(heading).update(0)
        show heading.where(level:1):set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:db,sticky:true,align(center,[Appendix #context counter(heading).display("A"): #it.body]))
        if count==0{heading(level:1)[Supplementary material]}
        contents(slot("appendix"))
      }
      for (k,t) in (("index",[Index]),("vita",[Curriculum Vitae])){
        if has(k) and (not meta.is_blind or k!="vita"){
          jump()
          show heading.where(level:1):it=>block(width:100%,above:0pt,below:db,sticky:true,align(center,it.body))
          front(t)
          slot(k)
        }
      }
    }
  }
}
