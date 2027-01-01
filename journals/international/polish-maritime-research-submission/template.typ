#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let mode=meta.at("document_part",default:"manuscript")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let aff(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let units=authors.map(aff).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:21mm,right:21mm),numbering:none,header:none,footer:none,header-ascent:12.5mm,footer-descent:12.5mm)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13.8pt,below:13.8pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1): h=>context block(width:100%,sticky:true,align(center,text(size:14pt,weight:"bold",upper([#if h.numbering!=none {numbering(h.numbering,..counter(heading).at(h.location()))+[ ]}#h.body]))))
  show heading.where(level:2): h=>context block(width:100%,sticky:true,text(size:12pt,weight:"bold",upper([#if h.numbering!=none {numbering(h.numbering,..counter(heading).at(h.location()))+[ ]}#h.body])))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set block(below:0pt)
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:1mm,stroke:(_,y)=>if y==0{(top:1pt,bottom:.5pt)}else{none})
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show table:t=>align(center,block(breakable:true,stroke:(bottom:1pt),t))
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:8pt,style:"italic")
  show figure.caption:c=>context{
    let cap=[#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body]
    block(width:100%,sticky:c.kind==table,below:if c.kind==image{9.2pt}else{5pt},{
      set par(justify:false,first-line-indent:0pt,leading:1.2pt)
      align(center,cap)
    })
  }
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  let title()={
    block(width:100%,sticky:true,{
      set par(justify:false,first-line-indent:0pt,leading:2.4pt)
      align(center,text(size:16pt,weight:"bold",meta.title))
    })
    v(13.8pt)
    if authors.len()>0{
      block(width:100%,{
        set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
        align(center,authors.map(a=>{
          let ids=aff(a).map(u=>str(units.position(x=>x==u)+1))
          [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]
        }).join(", "))
        for (i,u) in units.enumerate(){align(center,[#if units.len()>1{super(str(i+1))} #u])}
        for a in authors.filter(a=>has(a.at("email",default:""))){align(center,[#if a.at("corresponding",default:false){[#("*") ]}#a.name: #a.email])}
        for a in authors{
          let detail=("department","location","address","phone").map(k=>a.at(k,default:"")).filter(has)
          if detail.len()>0{align(center,[#a.name: #detail.join("; ")])}
          let orcid=a.at("orcid",default:"")
          if has(orcid){let uri=if orcid.starts-with("https://") or orcid.starts-with("http://"){orcid}else{"https://orcid.org/"+orcid};align(center,[#a.name: #link(uri)])}
          if has(a.at("present_address",default:"")){align(center,[#a.name — Present address: #a.present_address])}
        }
      })
    }
  }
  let refs()={
    if has(s("bib_manual")) or has(s("bibliography")){
      heading[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:8mm)}
      else{s("bib_manual")}
    }
  }
  if mode=="title-page"{title()}
  else if mode=="cover-letter"{
    heading[Cover Letter]
    title()
    if not blind{s("cover-letter")}
  }else if mode=="supplement"{
    heading[Supplementary Information]
    title()
    s("supplementary")
  }else{
    title()
    if has(s("abstract")){
      block(width:100%,above:11.5pt,below:11.5pt,{
        set text(size:10pt,style:"italic")
        set par(leading:1.5pt,spacing:1.5pt,justify:true)
        [*Abstract* #s("abstract")]
      })
    }
    if has(meta.keywords){
      block(width:100%,above:9.2pt,below:9.2pt,{
        set text(size:8pt)
        set par(justify:false,first-line-indent:0pt,leading:1.2pt)
        [*Keywords:* #meta.keywords]
      })
    }
    s("body")
    if has(s("conclusion")){heading[Conclusions];s("conclusion")}
    if not blind{
      if has(s("acknowledgements")){heading[Acknowledgements];s("acknowledgements")}
      if has(s("funding")){heading[Funding];s("funding")}
    }
    let ck=if blind{"conflict-of-interest-blind"}else{"conflict-of-interest"}
    if has(s(ck)){heading[Conflict of interest];s(ck)}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
    s("figures")
    s("tables")
    refs()
    if not blind and has(s("cover-letter")){block(text(style:"italic",[The cover letter accompanies the submission separately.]))}
    if has(s("supplementary")){block(text(style:"italic",[Supplementary information accompanies the submission separately.]))}
  }
}
