#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let a=if meta.is_blind {()} else {meta.authors}
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","ethics-statement","informed-consent","consent-for-publication"){k+"-blind"}else{k},default:[])
  let section(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let declaration(k,label)={
    block(width:100%,above:6pt,{
      set par(first-line-indent:0pt,leading:2.2pt)
      set text(style:"italic")
      [#strong(label): #if has(s(k)){s(k)}else{[NA]}]
    })
  }
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:right,header:context {
    if counter(page).get().first()>1 and has(g("running_title")){align(right,text(size:10pt,g("running_title")))}
  })
  set text(font:("Calibri",) + latin-sans,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:14.2pt,justify:false,leading:8pt,spacing:8pt)
  set heading(numbering:none)
  show heading:set block(sticky:true,above:13.5pt,below:6pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt))
  show table:set text(size:10pt)
  show table.cell:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  set footnote(numbering:"1")
  show footnote.entry:f=>context {if not query(<table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("admet-table-note").update(0)
    {
      show footnote:f=>{
        counter("admet-table-note").step()
        context{
          let mark=numbering("a",counter("admet-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<table-note>).after(start).before(here())){
        block(width:100%,above:4pt,text(size:10pt,[#super(m.value.mark) #m.value.body]))
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,text(size:10pt,p.note))}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let front()={
    set par(first-line-indent:0pt,leading:3pt)
    if has(meta.title){block(width:100%,below:8pt,text(size:18pt,weight:"bold",meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,text(size:14pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}]).join(", ",last:" and ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,style:"italic",[#super(str(i+1)) #u.name]))}
      for x in a{
        if has(x.at("email",default:"")){block(width:100%,text(size:10pt,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name; E-mail: #x.email]))}
        if has(x.at("note",default:"")){block(width:100%,[#x.name: #x.note])}
      }
      if has(g("corresponding_phone")) or has(g("corresponding_fax")){
        block(width:100%,text(size:10pt,[
          #if has(g("corresponding_phone")){[Tel.: #g("corresponding_phone")]}
          #if has(g("corresponding_fax")){[ Fax: #g("corresponding_fax")]}
        ]))
      }
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:3pt,hanging-indent:14pt)}else{s("bib_manual")}
    }
  }
  let appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let nodes=ap.at("children",default:(ap,))
      let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:nodes.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:8pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1,[Appendix])}
          nodes.slice(start,stop).join()
        }
      }
    }
  }
  let part=g("document_part",d:"main")
  if part in ("main","preview"){
    block(width:100%,below:3pt,text(size:12pt,style:"italic",g("article_type",d:"Original scientific paper")))
    front()
    let structure=(("abstract-background",[Background and Purpose]),("abstract-methods",[Experimental Approach]),("abstract-key-results",[Key Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or structure.any(x=>has(s(x.first()))){
      pad(left:25.5pt,right:21.55pt,{
        set par(first-line-indent:0pt,leading:2.2pt,spacing:6pt)
        set text(size:10pt)
        heading(numbering:none,outlined:false)[Abstract]
        for (k,label) in structure{
          if has(s(k)){[#strong(label): #s(k) ]}
        }
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{
      pad(x:25.5pt,{
        set par(first-line-indent:0pt,leading:4pt)
        heading(numbering:none,outlined:false)[Keywords]
        text(size:10pt,meta.keywords_list.join("; "))
      })
    }
    if has(g("running_title")){block(width:100%,[#strong[Running title:] #g("running_title")])}
    s("body")
    section("conclusion",[Conclusions])
    s("tables")
    s("figures")
    section("figure-legends",[Figure legends])
    heading(numbering:none,outlined:false)[Statements and declarations]
    if not meta.is_blind{
      declaration("funding",[Funding])
      declaration("acknowledgements",[Acknowledgements])
      declaration("author-contributions",[Author Contributions])
    }
    declaration("competing-interests",[Conflicts of interest])
    declaration("data-availability",[Data availability])
    declaration("ethics-statement",[Ethics approval])
    declaration("informed-consent",[Consent to participate])
    declaration("consent-for-publication",[Consent to publish])
    refs()
    appendix()
    if part=="main"{
      if has(s("supplementary")){emph[Supplementary material is supplied separately.]}
      if has(s("graphical-abstract")){emph[Graphical abstract supplied separately.]}
    }
  }
  if not meta.is_blind and (part=="cover" or (part=="preview" and (has(s("cover-letter")) or has(s("reviewer-suggestions"))))){
    if part=="preview"{pagebreak(weak:true)}
    heading(numbering:none,outlined:false)[Cover letter]
    front()
    s("cover-letter")
    section("reviewer-suggestions",[Suggested referees])
  }
  if part=="graphical-abstract"{
    set page(width:192pt,height:108pt,margin:0pt,numbering:none,header:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    section("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))){
    if part=="preview"{pagebreak(weak:true)}
    heading(numbering:none,outlined:false)[Supplementary material]
    s("supplementary")
    if part=="supplement"{refs()}
  }
}
