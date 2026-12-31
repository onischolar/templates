#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:context {
    if counter(page).get().first()>1{
      let prefix=if au.len()>0 {au.first().name+(if au.len()>1 {" et al."}else{""})+" / "}else{""}
      align(center,text(size:8pt,font:serif,prefix+"Acta Montanistica Slovaca"))
    }
  },footer:context {
    if counter(page).get().first()==1{
      text(size:8pt,font:serif,strong[Acta Montanistica Slovaca])
    }
  })
  set text(font:serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:7mm,all:true),leading:1.55pt,spacing:5.8pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:1.55pt)
  show heading:set block(width:100%,above:12pt,below:5.8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Tab.])
  set figure.caption(separator:[. ])
  show figure.caption:set text(font:serif,size:8pt,style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(font:sans)
    it
  }
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:1.2pt)
  show figure.caption:set block(width:100%,above:5pt,below:4pt,sticky:true)
  set table(align:left+top,inset:3pt,stroke:.5pt)
  show table:set text(size:8pt)
  show table:set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt)
  set math.equation(numbering:n=>[(#n)],supplement:[])
  let author-name(n)={
    let parts=n.split(" ")
    if parts.len()>1{parts.slice(0,-1).join(" ")+" "+upper(parts.last())}else{n}
  }
  let field(label,key,choice,private:false)={
    block(width:100%,above:7pt,below:3pt,sticky:true,strong(label))
    if not private or named{
      if has(s(key)){s(key)}
      else if g(choice)=="na"{[Not applicable.]}
    }
  }
  let side()={
    set text(size:8pt)
    set par(justify:false,first-line-indent:0pt,leading:1.2pt,spacing:3pt)
    if au.len()>0{
      strong[Authors’ affiliations and addresses:]
      for (i,a) in au.enumerate(){
        parbreak()
        [#super(str(i+1)) #a.at("affiliation",default:"")]
        if has(a.at("email",default:"")){linebreak();[e-mail: #a.email]}
      }
      let ca=au.filter(a=>a.at("corresponding",default:false))
      if ca.len()>0{
        parbreak()
        strong[\*Correspondence:]
        for a in ca{
          parbreak()
          a.name
          if has(a.at("affiliation",default:"")){linebreak();a.affiliation}
          if has(a.at("email",default:"")){linebreak();[e-mail: #a.email]}
        }
      }
      if has(s("funding")){parbreak();strong[Funding information:];linebreak();s("funding")}
      if has(s("acknowledgements")){parbreak();strong[Acknowledgement:];linebreak();s("acknowledgements")}
    }
  }
  v(26pt)
  block(width:100%,below:24pt,text(size:18pt,weight:"bold",meta.title))
  if au.len()>0{
    block(width:100%,below:22pt,text(size:12pt,style:"italic",weight:"bold",au.enumerate().map(((i,a))=>[
      #author-name(a.name)#if has(a.at("affiliation",default:"")){super(str(i+1))}#if a.at("corresponding",default:false){[\*]}
    ]).join(", ",last:" and ")))
  }
  let summary()={
    set par(justify:false,first-line-indent:0pt,leading:1.55pt,spacing:6pt)
    if has(s("abstract")){strong[Abstract];parbreak();s("abstract")}
    if meta.keywords_list.len()>0{parbreak();strong[Keywords];parbreak();meta.keywords_list.join(", ")}
  }
  if au.len()>0{
    grid(columns:(.38fr,.62fr),gutter:8pt,align:left+top,block(width:100%,fill:rgb("#F1F1F1"),inset:5pt,side()),summary())
  }else{summary()}
  if has(s("body")) or has(s("introduction")) or has(s("conclusion")) or slots.at("bib_entries",default:()).len()>0 or has(s("bib_manual")){
    pagebreak(weak:true)
  }
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
  heading([Declarations])
  field([1. Ethics approval and consent to participate],"ethics-statement","ethics_status")
  field([2. Informed consent],"informed-consent","consent_status")
  field([3. Consent for publication],"consent-for-publication","publication_status")
  field([4. Data availability],"data-availability","data_status")
  field([5. Funding],"funding","funding_status",private:true)
  field([6. Competing interests],"competing-interests","interests_status")
  field([7. Authors’ contributions],"author-contributions","contributions_status",private:true)
  field([8. Declaration of generative AI and AI-assisted technologies],"ai-declaration","ai_status")
  field([9. Trial, study, or review registration],"trial-registration","trial_status")
  field([10. Acknowledgements],"acknowledgements","ack_status",private:true)
  if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading([References])
    set par(justify:false,first-line-indent:0pt,leading:1.55pt,spacing:0pt)
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"hanging",hanging-indent:7mm,leading:1.55pt,entry-spacing:0pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[Appendix #numbering("A.1",..n.pos())])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    let nr(n)=[#numbering("A",calc.max(counter(heading).get().first(),1))#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    s("appendix")
  }
}
