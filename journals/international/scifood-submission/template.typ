#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let review=meta.at("article_type",default:"research")=="review"
  let blue=rgb("#4373B1")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:17.5mm,right:17.5mm,top:17.8mm,bottom:20mm),header-ascent:7mm,footer-descent:7mm,
    header:align(center,text(font:("Arial Black",)+latin-sans,weight:"bold",size:11pt)[Scifood]),
    footer:align(center,context{
      line(length:100%,stroke:.5pt+blue)
      align(center,counter(page).display("1"))
    }))
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:5mm,all:true),leading:1.65pt,spacing:3.5pt)
  set heading(numbering:none)
  show heading:set text(font:("Arial",)+latin-sans,size:11pt,weight:"bold",fill:blue)
  show heading:set block(width:100%,above:8pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt,style:"italic")
  set table(stroke:(x:none,y:.5pt),align:center+top)
  show table:set par(first-line-indent:0pt,leading:1.65pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  set figure.caption(separator:[ ])
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,align(left,{
    if it.numbering!=none{[#strong[#it.supplement #it.counter.display(it.numbering)] #it.body]}else{it.body}
  }))
  show footnote.entry:set text(size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  set math.equation(numbering:"(1)")
  let sec(t,k,level:1,force:false)=if force or has(s(k)){
    heading(level:1,numbering:none,if level==1{upper(t)}else{t})
    s(k)
  }
  block(width:100%,below:10pt,{
    set text(size:9.5pt)
    set par(first-line-indent:0pt,leading:1.4pt,justify:false)
    [Scifood]
    linebreak()
    [ISSN: 2989-4034 online]
    linebreak()
    link("https://scifood.eu")
  })
  block(width:100%,above:14pt,below:13pt,align(center,text(font:("Arial Black",)+latin-sans,size:14pt,weight:"bold",fill:rgb("#3074B6"),meta.title)))
  if au.len()>0{
    block(width:100%,below:12pt,align(center,text(size:14pt,weight:"bold",style:"italic",au.map(a=>a.name).join(", "))))
  }
  if has(s("abstract")){
    block(width:100%,fill:rgb("#EEF0F9"),inset:5pt,below:10pt,{
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
      heading(numbering:none,[ABSTRACT])
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:5pt,below:10pt,{
      set par(first-line-indent:0pt)
      line(length:100%,stroke:.5pt+blue)
      [#text(font:("Arial",)+latin-sans,fill:blue,weight:"bold")[Keywords:] #meta.keywords_list.join(", ")]
      parbreak()
      line(length:100%,stroke:.5pt+blue)
    })
  }
  sec([Introduction],"introduction")
  sec([Scientific Hypothesis],"hypothesis",level:2)
  sec([Objectives],"objectives",level:2)
  sec([Material and Methods],"methods")
  for (k,t) in (("samples","Samples"),("chemicals","Chemicals"),("biological-materials","Animals, Plants and Biological Materials"),("instruments","Instruments"),("laboratory-methods","Laboratory Methods"),("experiment","Description of the Experiment"),("quality-assurance","Quality Assurance"),("data-availability","Data Access"),("statistical-analysis","Statistical Analysis"),("transparency","Reporting and transparency statement")){
    sec(t,k,level:2)
  }
  {
    set heading(numbering:"1.1.") if review
    s("body")
  }
  sec([Results and Discussion],"results")
  sec([Discussion],"discussion",level:2)
  sec([Limitations],"limitations",level:2)
  sec([Conclusion],"conclusion")
  if has(s("bibliography")){
    heading([REFERENCES])
    {
      set text(size:9.5pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:2pt)
      s("bibliography")
    }
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if named{
    sec([Funds:],"funding",level:2,force:true)
    heading(level:1,numbering:none,[Acknowledgments:])
    if has(s("acknowledgements")){s("acknowledgements")}else{[-]}
    sec([Competing Interests:],"competing-interests",level:2,force:true)
    sec([Ethical Statement:],"ethics",level:2,force:true)
    sec([AI Statement:],"ai-declaration",level:2,force:true)
    if au.len()>0 or has(s("author-contributions")) or has(s("contact-address")){
      heading(level:1,[Contact Address:])
      for a in au{
        block(width:100%,above:5pt,below:5pt,{
          set par(first-line-indent:0pt,justify:false)
          strong(a.name)
          for (k,t) in (("affiliation","Affiliation"),("email","E-mail"),("orcid","ORCID")){
            let v=a.at(k,default:"")
            if has(v){parbreak();[#t: #v]}
          }
        })
      }
      {set par(first-line-indent:0pt);s("contact-address")}
      if has(s("author-contributions")){parbreak();[ *Author contribution:* #s("author-contributions")]}
      if au.any(a=>a.at("corresponding",default:false)){parbreak();[ *Corresponding author:* #au.filter(a=>a.at("corresponding",default:false)).map(a=>a.name).join(", ")]}
    }
    if has(s("billing-information")) or has(s("reviewer-nomination")){
      pagebreak(weak:true)
      sec([The Billing Information],"billing-information")
      sec([The Reviewer Nomination],"reviewer-nomination")
    }
  }else{
    sec([Competing Interests:],"blind-competing-interests",level:2,force:true)
    sec([Ethical Statement:],"blind-ethics",level:2,force:true)
    sec([AI Statement:],"blind-ai-declaration",level:2,force:true)
  }
}
