#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:(top:53.5mm,bottom:53.5mm,left:37.5mm,right:37.5mm),numbering:"1",footer:context{align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))})
  set text(font:("Arial",)+latin-sans,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:3.5pt)
  let sect(..n)=if n.pos().len()==1{numbering("I.",n.pos().first())}else{numbering("I.1",..n.pos())}
  set heading(numbering:sect)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:10pt,below:6pt)
  show heading.where(level:1):h=>block(width:100%,inset:(left:85pt),sticky:true,above:10pt,below:6pt,h)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"normal")
  show heading.where(level:4):set text(size:10pt,style:"italic")
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>context{
    block(width:100%,sticky:true,above:6pt,below:6pt,{
      set text(size:10pt,weight:"bold")
      set par(justify:false,first-line-indent:0pt,leading:3pt)
      if it.numbering!=none{align(right,[#it.supplement #it.counter.display(it.numbering)])}
      align(center,text(size:11pt,it.body))
    })
  }
  set table(align:left+top,stroke:0.5pt)
  show table:set text(size:10pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show footnote.entry:set text(size:9pt,style:"italic")
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:2pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let field(t,b,num:none)=if has(b){heading(level:1,numbering:num,t);b}
  let titleblock()={
    block(above:0pt,below:30pt,sticky:true,{set par(justify:false,first-line-indent:0pt,leading:5pt);text(size:20pt,weight:"bold",meta.title)})
    if not meta.is_blind and au.len()>0{
      align(center,{
        set text(size:11pt,weight:"bold")
        for (i,a) in au.enumerate(){
          if i>0{[, ]}
          a.name
          let aff=a.at("affiliation",default:"")
          let mail=a.at("email",default:"")
          if has(aff) or has(mail){
            footnote(numbering:if a.at("corresponding",default:false){n=>[\*]}else{"1"},[#aff #if has(mail){[E-mail: #mail]}])
          }else if a.at("corresponding",default:false){super([\*])}
        }
      })
    }
  }
  let cover()={
    heading(level:1,numbering:none,"Cover letter")
    if not meta.is_blind{
      field("Novelty and contribution",p("novelty"))
      field("Submission declaration",p("status_declaration"))
    }
  }
  if mode=="cover-letter"{titleblock();cover()}
  else{
    titleblock()
    if has(s("abstract")){
      heading(level:1,numbering:none,"Abstract")
      text(style:"italic",s("abstract"))
    }
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
    if has(p("jel")){parbreak();[*JEL Classification:* #p("jel")]}
    field("Introduction",s("introduction"),num:sect)
    s("body")
    field("Conclusion",s("conclusion"),num:sect)
    if not meta.is_blind{
      field("Acknowledgements",s("acknowledgements"))
      field("Funding",s("funding"))
      field("Conflict of interest",s("conflict-of-interest"))
      if mode=="manuscript" and (has(p("novelty")) or has(p("status_declaration"))){parbreak();[The cover-letter statements are in the Cover letter / title page export.]}
    }
    field("References",s("bibliography"))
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
    if mode=="complete" and not meta.is_blind and (has(p("novelty")) or has(p("status_declaration"))){pagebreak(weak:true);cover()}
  }
}
