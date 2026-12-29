#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:(left:37.4mm,right:37.5mm,top:43mm,bottom:57mm),numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:14.2pt,all:true),leading:1.5pt,spacing:1.5pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:11.4pt,below:11.4pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:2):set block(sticky:true,above:7.55pt,below:7.55pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set align(center)
  show figure.caption:it=>context{
    block(width:100%,sticky:true,above:5pt,below:5pt,{
      set par(justify:false,first-line-indent:0pt,leading:2pt)
      align(center,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering). ])}#it.body])
    })
  }
  set table(align:center+horizon)
  show table:set text(size:10pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)")
  let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
  let app-eq(n)=[(#app-num(n))]
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else if e!=none and e.func()==math.equation and e.numbering!=none{
      let n=counter(math.equation).at(e.location()).first()
      link(it.target,if e.numbering==app-eq{[(#numbering("A",counter(heading).at(e.location()).first()).#n)]}else{numbering(e.numbering,n)})
    }else{it}
  }
  let field(t,b,numbered:false)=if has(b){heading(level:1,numbering:if numbered{"1.1."}else{none},t);b}
  set par(first-line-indent:0pt)
  if mode=="manuscript"{
    block(width:100%,below:18pt,[#text(size:10pt,weight:"bold",[ROMANIAN JOURNAL OF INFORMATION SCIENCE AND TECHNOLOGY])])
  }
  align(center,par(justify: false, first-line-indent: 0pt, text(size:17pt,weight:"bold",hyphenate:false,meta.title)))
  if not meta.is_blind and au.len()>0{
    v(14pt)
    let af=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
    align(center,text(size:12pt,{
      for (i,a) in au.enumerate(){
        if i>0{if i==au.len() - 1{[ and ]}else{[, ]}}
        a.name
        let x=a.at("affiliation",default:"")
        if has(x){super(str(af.position(v=>v==x)+1))}
        if a.at("corresponding",default:false){super([\*])}
      }
    }))
    v(6.35pt)
    for (i,x) in af.enumerate(){align(center,text(size:9pt,[#super(str(i+1)) #x]));parbreak()}
    let mails=au.filter(a=>has(a.at("email",default:"")))
    if mails.len()>0{
      align(center,text(font:("Courier New",)+mono-stack,size:9pt,[Email: #mails.map(a=>[ #a.email #if a.at("corresponding",default:false){[\*]}]).join(", ")]))
    }
    if au.any(a=>a.at("corresponding",default:false)){align(center,text(size:9pt,[\* Corresponding author]))}
  }
  v(9pt)
  {
    set text(size:9pt)
    set par(justify:true,first-line-indent:(amount:17.9pt,all:true),leading:1.35pt,spacing:4pt)
    if has(s("abstract")){[*Abstract.* #s("abstract")]}
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join("; ")]}
  }
  if mode=="manuscript"{
    set par(justify:true,first-line-indent:(amount:14.2pt,all:true),leading:1.5pt,spacing:1.5pt)
    field("Introduction",s("introduction"),numbered:true)
    s("body")
    field("Conclusions",s("conclusion"),numbered:true)
    if not meta.is_blind{
      if has(s("acknowledgements")) or has(s("funding")){
        parbreak()
        [*Acknowledgement.* #s("acknowledgements") #s("funding")]
      }
      if has(s("ai-declaration")){parbreak();[*Declaration of AI use.* #s("ai-declaration")]}
    }
    if has(s("bibliography")){
      heading(level:1,numbering:none,"References")
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
      s("bibliography")
    }
    if has(s("appendix")){
      heading(level:1,numbering:none,"Appendices")
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show figure.where(kind:image):set figure(numbering:app-num)
      show figure.where(kind:table):set figure(numbering:app-num)
      set math.equation(numbering:app-eq)
      show heading.where(level:1,numbering:"A.1"):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    }
  }
}
