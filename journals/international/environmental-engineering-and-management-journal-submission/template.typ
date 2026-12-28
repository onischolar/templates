#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"manuscript")
  let authors=meta.authors
  set document(title:meta.title,author:if meta.is_blind{()}else{authors.map(a=>a.name)})
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:right+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.25cm,all:true),leading:8.7pt,spacing:8.7pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if mode=="manuscript" and meta.at("line_numbers",default:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:15pt,below:8pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  set table(align:left+top,stroke:0.5pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
  set footnote.entry(separator:[]) if mode=="figure-captions"
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show footnote.entry:entry=>context{if not (mode=="figure-captions") or not query(<eemj-source-footnote>).any(m=>m.value==entry.note.location()){entry}}
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(title,body,numbered:false)=if has(body){heading(level:1,numbering:if numbered{"1.1"}else{none},title);body}
  let appendices()={
    if has(s("appendix")){
      heading(level:1,numbering:none,"Appendices")
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let app(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app)
      show figure.where(kind:table):set figure(numbering:app)
      set math.equation(numbering:n=>[(#app(n))])
      show heading.where(level:1,numbering:"A.1"):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    }
  }
  let maincontent()={
    field("Introduction",s("introduction"),numbered:true)
    s("body")
    field("Conclusions",s("conclusion"),numbered:true)
    s("tables")
    s("figures")
    appendices()
  }
  if mode=="figure-captions"{
    heading(level:1,numbering:none,"Figure captions")
    if has(meta.title){strong(meta.title);parbreak()}
    {
      show figure: f=>context{
        if f.kind==image{
          let q=oni-parts(f)
          let n=counter(figure.where(kind:image)).at(f.location()).first()
          pdf.artifact([#metadata((n:n,label:if f.numbering==none{none}else{numbering(f.numbering,n)},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note}))<eemj-captions>])
        }
      }
      show selector(text).or(raw).or(quote):none
      show math.equation:none
      show table:none
      show heading:none
      show ref:none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<eemj-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(maincontent())
    }
    context for c in query(<eemj-captions>).map(x=>x.value){
      block(width:100%,above:7pt,below:5pt,[*Fig. #c.label.* #if c.title!=none{c.title}])
      if c.translated!=none{block(c.translated)}
      if c.note!=none{block(c.note)}
    }
  }else{
    {
      set par(justify:false,first-line-indent:0pt,leading:8.7pt)
      align(center,text(size:14pt,weight:"bold",upper(meta.title)))
      if not meta.is_blind and authors.len()>0{
        let affs=authors.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
        align(center,strong({
          for (i,a) in authors.enumerate(){
            if i>0{[, ]}
            a.name
            let aff=a.at("affiliation",default:"")
            if has(aff) and authors.len()>1{super(str(affs.position(x=>x==aff)+1))}
            if a.at("corresponding",default:false){
              let mail=a.at("email",default:"")
              if has(mail) or has(p("phone")) or has(p("fax")){
                footnote(numbering:n=>[\*],{
                  [Author to whom all correspondence should be addressed:]
                  if has(mail){[ e-mail: #mail]}
                  if has(p("phone")){[; Phone: #p("phone")]}
                  if has(p("fax")){[; Fax: #p("fax")]}
                })
              }else{super([\*])}
            }
          }
        }))
        for (i,aff) in affs.enumerate(){align(center,[#if authors.len()>1{super(str(i+1))} #aff]);parbreak()}
      }
      if has(s("abstract")){field("Abstract",s("abstract"))}
      if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.sorted().join(", ")]}
    }
    field("Introduction",s("introduction"),numbered:true)
    s("body")
    field("Conclusions",s("conclusion"),numbered:true)
    if not meta.is_blind{field("Acknowledgements",s("acknowledgements"))}
    field("Conflict of interest",s("conflict-of-interest"))
    if has(s("bibliography")){
      field("References",{
        set par(justify:false,first-line-indent:0pt)
        s("bibliography")
      })
    }
    s("tables")
    s("figures")
    appendices()
  }
}
