#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let output=g("output",d:"complete")
  let complete=output=="complete"
  let words=(abstract:"Abstract", refs:"References",figure:"Figure",table:"Table",figures:"Figures (checking copy)",tables:"Tables (checking copy)",fund:"Funding",ack:"Acknowledgements",coi:"Disclosures",appendix:"Appendix",supp:"Supplementary material")
  let t(k)=words.at(k)
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:none)
  set par(leading:3.6pt,spacing:7pt,first-line-indent:0pt,justify:false)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:t("figure"))
  show figure.where(kind:table):set figure(supplement:t("table"))
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
  let notice(c)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",c))
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if named and authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let u=unit(a)
      [#a.name#if u.len()>0{[ (#u.join(", "))]}]
    }).join(", "))
    for a in authors.filter(a=>has(a.at("email",default:""))){
      block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(t("refs"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:4pt,hanging-indent:0.5in)}
    else{s("bib_manual")}
  }
  notice([Competitive short paper: up to 500 words, excluding APA 7 references; separate summary statement up to 75 words. Figures are not accepted in the short paper. Declare any generative AI use within the paper. Enter the fields in Oxford Abstracts. The PDF is a checking copy.])
  if not complete and named{notice([Enable anonymous review to check the short paper without author identifiers.])}
  show figure.where(kind:image):f=>if complete{f}else{context{
    let parts=oni-parts(f)
    let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
    pdf.artifact([#metadata((number:n,title:if parts==none{none}else{parts.title}))])
    notice([Figure #n is not accepted in the competitive short paper; retained under Export → Complete checking copy.])
  }}
  if has(s("body")){
    heading[Competitive short paper]
    s("body")
  }
  if has(s("tables")){
    if complete{heading[Tables (checking copy)]}
    s("tables")
  }
  if has(s("ai-disclosure")){
    heading[AI use disclosure]
    s("ai-disclosure")
  }
  bib()
  if has(s("abstract")){
    heading[Summary statement for the programme]
    s("abstract")
  }
  if complete{
    if has(s("figures")){heading[Figures (checking copy)];s("figures")}
    if named{
      section("funding",t("fund"))
      section("acknowledgements",t("ack"))
    }
    let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(disclosure){heading(t("coi"));disclosure;parbreak()}
    if has(s("appendix")){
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
          set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:t("appendix"))
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([#t("appendix") #letter. #h.body]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cuts.len()==0{heading(t("appendix"))}
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    section("supplementary",t("supp"))
  }else{
    if has(s("figures")){notice([Figures are not accepted in the competitive short paper. They remain in the complete checking copy.])}
    if (
      has(s("appendix")) or has(s("supplementary"))
      or (named and (has(s("funding")) or has(s("acknowledgements")) or has(s("competing-interests"))))
      or (not named and has(s("competing-interests-blind")))
    ){notice([Additional material remains under Export → Complete checking copy.])}
  }
  if (has(g("track")) or has(g("research_stage")) or has(g("primary_keyword")) or meta.keywords_list.len()>0
      or (named and (has(g("student_status")) or has(g("presenter"))))){
    heading[Separate website fields]
    field("Track:",g("track"))
    field("Research stage:",g("research_stage"))
    field("Predefined keyword:",g("primary_keyword"))
    if meta.keywords_list.len()>0{
      field("Free-response keywords:",meta.keywords_list.join("; "))
      if meta.keywords_list.len()>2{notice([Select two free-response keywords in the submission system.])}
    }
    if named{
      field("Submitting author is a PhD student:",g("student_status"))
      field("Presenting author:",g("presenter"))
    }
  }
}
