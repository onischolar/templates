#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=au.map(units).flatten().dedup()
  let contacts=au.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.87pt,spacing:8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set align(left)
  set table(inset:4pt,align:left+top,stroke:0.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt)
  show table.cell:set footnote(numbering:n=>emph(numbering("a",n)))
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statement(k,label,flag:none)={
    heading(numbering:none,outlined:false,label)
    if has(safe(k)){safe(k);parbreak()}else if flag!=none and g(flag,d:false){[None];parbreak()}
  }
  let title()={
    if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
    if au.len()>0{
      block(width:100%,below:8pt,au.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("present_address",default:"")){if units(a).len()>0{super(",")};footnote(a.present_address,numbering:n=>str(orgs.len()+n))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in contacts{
        block(width:100%,below:4pt,[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, Phone: #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}])
      }
      if has(g("correspondence_address")){block([*Postal address:* #g("correspondence_address")])}
      if has(g("fax")){block([*Fax:* #g("fax")])}
    }
  }
  let abstract-and-text()={
    if has(s("abstract")){
      s("abstract");parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    sec("introduction",[Introduction]);s("body")
    sec("methods",[Material and Methods]);sec("ethical-approval",[Ethical Approval Statement],allow:named);sec("ethical-approval-blind",[Ethical Approval Statement],allow:not named)
    sec("results",[Results]);sec("discussion",[Discussion]);sec("conclusion",[Conclusion])
    s("figures");s("tables");sec("figure-legends",[Figure legends])
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let nodes=doc.at("children",default:(doc,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none,outlined:false)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
        e
      }
    }
  }
  if mode=="cover-letter"{title();sec("cover-letter",[Cover letter],allow:named);return}
  title()
  if has(s("abstract")) or has(s("body")) or has(s("introduction")){pagebreak(weak:true)}
  counter(footnote).update(0)
  abstract-and-text()
  sec("acknowledgements",[Acknowledgement],allow:named)
  statement("disclaimer",[Disclaimer],flag:"no_disclaimer")
  statement("competing-interests",[Conflict of Interest],flag:"no_competing_interests")
  statement("funding",[Source of Funding],flag:"no_funding")
  sec("ai-declaration",[Declaration on Use of Generative AI],allow:named)
  sec("ai-declaration-blind",[Declaration on Use of Generative AI],allow:not named)
  if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.87pt,entry-spacing:8pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  sec("author-contributions",[Contribution of Authors],allow:named)
  appendix()
  sec("supplementary",[Supplementary material])
  if named and has(s("cover-letter")){
    if mode=="complete"{pagebreak(weak:true);title();sec("cover-letter",[Cover letter])}
    else{block([The cover letter is submitted separately.])}
  }
}
