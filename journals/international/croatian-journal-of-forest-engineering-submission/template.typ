#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:right+bottom)
  set text(font:("Tahoma",)+latin-sans,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1pt,spacing:4pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if mode=="manuscript" and meta.at("line_numbers",default:true)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show heading:set block(sticky:true,above:3pt,below:6pt)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:it=>block(width:100%,sticky:true,above:4pt,below:4pt,align(center,{
    set text(size:10pt)
    set par(justify:true,first-line-indent:0pt,leading:1pt)
    if it.numbering!=none{
      strong([#it.supplement #context it.counter.display(it.numbering)#if it.kind==table{[.]} ])
    }
    it.body
  }))
  set table(align:left+top)
  show table:set par(justify:false,first-line-indent:0pt,leading:1pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let app-heading(..numbers)=if numbers.pos().len()==1{[Appendix #numbering("A",numbers.pos().first())]}else{numbering("A.1",..numbers.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(name,body,numbered:false)=if has(body){heading(level:1,numbering:if numbered{"1.1."}else{none},name);body}
  let appendix()=if has(s("appendix")){
    context{
    let saved=counter(heading).get()
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[Appendix])
    let app(n)=[#numbering("A",counter(heading).get().first())#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
    counter(heading).update(saved)
    }
  }
  show footnote.entry:e=>context{if mode=="manuscript" or not query(<crojfe-source-footnote>).any(m=>m.value==e.note.location()){e}}
  if mode=="tables"{
    strong(meta.title)
    parbreak()
    {
      show figure:f=>context{
        if f.kind==table{
          let q=oni-parts(f)
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
          pdf.artifact([#metadata((body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},note:if q==none{none}else{q.note},translated:if q==none{none}else{q.translated},label:nr))<crojfe-tables>])
        }
      }
      show table:t=>pdf.artifact([#metadata((body:t,title:none,note:none,translated:none,label:none))<crojfe-tables>])
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<crojfe-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({s("introduction");s("body");s("conclusion");appendix();s("supplementary")})
    }
    context{
      let items=query(<crojfe-tables>).map(m=>m.value)
      for (i,a) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        let cap=if a.label==none{none}else{[Table #a.label. #if a.title!=none{a.title}]}
        show figure.where(kind:table):set block(breakable:true)
        figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
        if a.translated!=none{a.translated}
        if a.note!=none{a.note}
      }
    }
  }else{
  align(left,text(size:14pt,weight:"bold",meta.title))
  if not meta.is_blind and au.len()>0{
    block(width:100%,above:3pt,below:6pt,align(center,text(size:12pt,weight:"bold",au.map(a=>a.name).join(", "))))
  }
  if has(s("abstract")){
    heading(level:1,numbering:none,"Abstract")
    set par(leading:3pt)
    s("abstract")
  }
  if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join("; ")]}
  field("Introduction",s("introduction"),numbered:true)
  s("body")
  field("Conclusions",s("conclusion"),numbered:true)
  field("Patents",s("patents"),numbered:true)
  if not meta.is_blind{
    field("Acknowledgments",s("acknowledgements")+s("funding"))
    field("Author Contributions",s("author-contributions"))
  }
  if has(s("body")) or has(s("conflict-of-interest")){
    heading(level:1,numbering:none,"Conflicts of Interest")
    if has(s("conflict-of-interest")){s("conflict-of-interest")}else{[Statement not provided.]}
  }
  field("Ethics approval",s("ethics-statement"))
  appendix()
  field("References",s("bibliography"),numbered:true)
  field("Supplementary material",s("supplementary"))
  if not meta.is_blind and au.len()>0{
    heading(level:1,numbering:none,"Authors’ addresses")
    for a in au{
      strong(a.name)
      if a.at("corresponding",default:false){[ \*]}
      parbreak()
      if has(a.at("email",default:"")){[E-mail: #a.email];parbreak()}
      if has(a.at("affiliation",default:"")){a.affiliation;parbreak()}
    }
    if au.any(a=>a.at("corresponding",default:false)){[\* Corresponding author];parbreak()}
  }
  if has(s("body")){[Type of the Manuscript: #meta.at("article_type",default:"Original scientific paper")]}
}
}
