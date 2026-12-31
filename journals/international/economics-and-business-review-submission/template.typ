#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Figure")
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Calibri",)+latin-sans,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:8.7pt,spacing:8.7pt)
  let section-number(..nums)=if nums.pos().first()==0{[]}else{numbering("1.1",..nums.pos())}
  set heading(numbering:section-number)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:15pt,below:8.7pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  let heading-name(x)=if x.func()==text{x.text}else if x.has("children"){x.children.map(heading-name).join()}else if x.has("body"){heading-name(x.body)}else{""}
  let special(h)=h.level==1 and h.numbering!=none and lower(heading-name(h.body)) in ("introduction","conclusion","conclusions")
  show heading.where(level:1):h=>{
    if special(h){
      if lower(heading-name(h.body))=="introduction"{counter(heading).update(0)}
      block(sticky:true,width:100%,h.body)
    }else{h}
  }
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else if e!=none and e.func()==heading and (special(e) or (e.numbering==section-number and counter(heading).at(e.location()).first()==0)){link(it.target,e.body)}else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:8.7pt,entry-spacing:8.7pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let part=g("export_part")
  let accepted=g("publication_stage")=="accepted"
  let titleblock(show-title:true)={
    if show-title{align(center,text(size:14pt,weight:"bold",meta.title))}
    if not meta.is_blind{
      set par(first-line-indent:0pt,justify:false)
      if accepted{
        let n=au.len()
        for (i,a) in au.enumerate(){
          let note={
            for key in ("affiliation","email","orcid"){
              let x=a.at(key,default:"")
              if has(x){x;parbreak()}
            }
            if has(g("postal_address")){g("postal_address");parbreak()}
            if i==0{
              s("author-note")
              if has(s("acknowledgements")){parbreak();s("acknowledgements")}
              if has(s("funding")){parbreak();s("funding")}
              if has(s("previous-version")){parbreak();s("previous-version")}
            }
            if a.at("corresponding",default:false){parbreak();[Contact author]}
          }
          [#a.name#if has(note){footnote(numbering:"a",note)}]
          if i < n - 1{[, ]}
        }
        parbreak()
        counter(footnote).update(0)
      }else{
        authors()
        if has(g("postal_address")){g("postal_address");parbreak()}
        field([Acknowledgements],s("acknowledgements"))
        field([Funding],s("funding"))
        if has(s("previous-version")){footnote(s("previous-version"))}
      }
    }
    abstract([Abstract],s("abstract"),meta.keywords_list.join(", "))
    if has(g("jel_codes")){parbreak();[ *JEL codes:* #g("jel_codes") ]}
  }
  show footnote.entry:set text(size:10pt,font:("Calibri",)+latin-sans)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  show figure.caption:set figure.caption(position:top) 
  show figure.where(kind:image):set figure.caption(position:bottom)
  if part=="annex"{appendix()}
  else if part=="title"{titleblock()}
  else{
    titleblock()
    field([Introduction],s("introduction"))
    if has(s("body")){
      s("body")
    }
    field([Conclusions],s("conclusion"))
    field([Open Science Practices],s("open-science"))
    heading(level:1,numbering:none,[Declaration of Generative AI Use])
    if has(s("ai-declaration")){s("ai-declaration")}else if g("ai_use")=="none"{[The authors have not used any generative AI in the preparation of this work.]}else{[Not declared.]}
    field([Competing interests],s("competing-interests"))
    if not meta.is_blind{
      field([Ethics],s("ethics-statement"))
      field([Data availability],s("data-availability"))
    }
    bib-section([References])
    if g("annex_mode")=="separate" and part!="complete"{
      if has(s("appendix")){[Annexes are exported separately using Supplementary annexes.]}
    }else{appendix()}
    s("figures");s("tables");s("figure-legends")
  }
}
