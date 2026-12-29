#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let portal=g("output",d:"complete")=="portal"
  set document(title:meta.title,author:if portal{()}else{authors.map(a=>a.name)},keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let research=g("category",d:"research")=="research"
  if not portal{
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and not portal and authors.len()>0{
      block(width:100%,below:7pt,authors.map(a=>{
        let u=unit(a)
        [#a.name#if u.len()>0{[ (#u.join(", "))]}]
      }).join(", "))
      for a in authors.filter(a=>has(a.at("email",default:""))){
        block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
      }
    }
    notice[ONS abstract draft: title in Title Case without punctuation; body including headings maximum 385 words. Copy only the abstract body, without title, identifying information or references, into the online submission. The complete copy retains all source material. One table or figure may be attached as JPEG or PNG.]
  }
  let body-fields()={
    if research{
      section("purpose",[Purpose])
      section("background",[Background/Significance])
      section("methods",[Methods])
      section("results",[Findings and Interpretations])
    }else{
      section("background",[Background/Significance])
      section("purpose",[Purpose])
      section("methods",[Interventions])
      section("results",[Results])
    }
    section("discussion",[Discussion])
    if has(s("abstract")) or has(s("body")){
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("body")){s("body");parbreak()}
    }
  }
  if portal{
    {
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let parts=oni-parts(f)
      let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
      pdf.artifact([#metadata((number:n,title:if parts==none{none}else{parts.title}))])
      block(width:100%,above:5pt,below:5pt,align(left,[#f.supplement #n — attach the figure or table as a JPEG or PNG in the submission portal. See the complete checking copy.]))
    }
    show table:t=>pdf.artifact(notice[Attach the table as a JPEG or PNG in the submission portal. The complete checking copy retains this table.])
      body-fields()
    }
    if not ("purpose","background","methods","results","discussion","abstract","body").any(k=>has(s(k))){
      notice[No abstract body has been entered. The title and submission details are available in the complete checking copy.]
    }
    if has(s("figures")) or has(s("tables")){notice[Attach the permitted table or figure as a JPEG or PNG. The complete checking copy retains all artwork.]}
    if has(s("bibliography")) or has(s("bib_manual")){notice[ONS does not permit references in the submitted abstract. Any citation markers in this draft are for checking only; the full sources remain in the complete checking copy.]}
    if has(s("appendix")) or has(s("supplementary")){notice[Additional material remains in the complete checking copy.]}
    let ethics=if named{s("ethics")}else{s("ethics-blind")}
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(ethics) or has(disclosure) or (named and (has(s("funding")) or has(s("acknowledgements")))){notice[Ethics, disclosures and author support details remain in the complete checking copy.]}
    if meta.keywords_list.len()>0{notice[Keywords remain in the complete checking copy.]}
  }else{
    if ("purpose","background","methods","results","discussion","abstract","body").any(k=>has(s(k))){heading[Abstract body]}
    body-fields()
    if has(s("figures")){heading[Figures (attachment checking copy)];s("figures")}
    if has(s("tables")){heading[Tables (attachment checking copy)];s("tables")}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading[References (checking copy only)]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
      else{s("bib_manual")}
    }
    let ethics=if named{s("ethics")}else{s("ethics-blind")}
    if has(ethics){heading[Ethics approval (checking copy)];ethics;parbreak()}
    if named{section("funding",[Funding (checking copy)])}
    if named{section("acknowledgements",[Acknowledgements (checking copy)])}
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading[Disclosures (checking copy)];disclosure;parbreak()}
    let category=g("category",d:"research")
    heading[Submission details]
    field([Abstract category:],if category=="research"{"Research"}else if category=="ebp"{"Evidence-Based Practice / Quality Improvement"}else{"Industry-supported"})
    if named{field([Primary author:],g("presenter"))}
    if meta.keywords_list.len()>0{field([Keywords (checking copy):],meta.keywords_list.join("; "))}
    if has(s("appendix")){
      heading[Appendix (checking copy)]
      let material=s("appendix")
      let nodes=material.at("children",default:(material,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      counter(heading).update(0)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:"Appendix")
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter. #h.body]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    section("supplementary",[Supplementary material (checking copy)])
  }
}
