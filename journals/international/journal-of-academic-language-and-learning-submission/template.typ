#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:42.55pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let lead=2.55pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:30mm,top:25.4mm,bottom:20mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:8.55pt,justify:true)
  set heading(numbering:"1.1")
  let h-number(h)=context{if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location()))#if h.depth==1{[.]} ]}}
  show heading:h=>block(width:100%,above:if h.depth==1{18.55pt}else{14.55pt},below:2.55pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    set text(font:("Arial",)+latin-sans,size:if h.depth==1{12pt}else if h.depth==2{10.5pt}else{10pt},weight:if h.depth<=2{"bold"}else{"regular"},style:if h.depth>=3{"italic"}else{"normal"})
    h-number(h);h.body
  })
  set enum(numbering:"1.")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:8.55pt)
  show figure.caption:c=>block(width:100%,inset:if c.supplement==[Figure]{(left:70.9pt)}else{(left:0pt)},sticky:true,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering). ])}
    c.body
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show:oni-figures
  let title()=if has(meta.title){v(42pt);block(width:100%,below:12pt,sticky:true,{set par(justify:false);text(font:("Arial",)+latin-sans,size:18pt,weight:"bold",hyphenate:false,meta.title)})}
  let authors()={
    if named{
      for a in au{
        block(width:100%,above:6pt,text(font:("Arial",)+latin-sans,size:11pt,weight:"bold",a.name))
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        if units.len()>0{block(width:100%,text(size:10pt,style:"italic",units.join("; ")))}
        if has(a.at("address",default:"")){block(width:100%,text(size:10pt,a.address))}
        if has(a.at("email",default:"")){block([#text(size:10pt,[Email: #a.email])])}
        if has(a.at("orcid",default:"")){block([#text(size:10pt,[ORCID: #a.orcid])])}
        if has(a.at("present_address",default:"")){block([#text(size:10pt,[Present address: #a.present_address])])}
      }
    }else{block(text(font:("Arial",)+latin-sans,weight:"bold",[Author details withheld for review]));block(text(size:10pt,style:"italic",[Affiliation withheld]))}
  }
  let abstract()={
    if has(s("abstract")){block(width:100%,inset:(left:42.55pt),above:12pt,s("abstract"))}
    if meta.keywords_list.len()>0{block(width:100%,inset:(left:42.55pt),[*Key Words:* #meta.keywords_list.join(", ")])}
  }
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let field-name(k,h)=if has(safe(k)){block(width:100%,[#strong(h): #safe(k)])}
  let declarations()={
    if ("ethics","conflicts","ai-declaration","copyright").any(k=>has(safe(k))) or g("conflict_status")=="none"{
      heading(numbering:none)[Declarations]
      field-name("ethics",[Ethics approval])
      if has(safe("conflicts")){field-name("conflicts",[Competing / conflict of interests])}
      else if g("conflict_status")=="none"{block([*Competing / conflict of interests:* The author(s) declare no conflict of interest.])}
      if has(safe("ai-declaration")){
        let statement="The authors have reviewed all content and wordings created by the generative AI tool(s) used, edited this content as needed, and take full responsibility for the content of the publication."
        field-name("ai-declaration",[Use of Generative AI])
        if g("ai_review_confirmed",d:false) and not number-text(safe("ai-declaration")).contains(statement){block(statement)}
      }
      field-name("copyright",[Copyright on teaching materials])
    }
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:18.55pt,below:2.55pt,sticky:true,text(font:("Arial",)+latin-sans,size:12pt,weight:"bold",[Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n));set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:6.55pt,hanging-indent:35.45pt)}else{s("bib_manual")}
  }
  title()
  if mode=="supplement"{sec("supplement",[Supplementary material]);return}
  authors();abstract()
  s("body");s("figures");s("tables")
  if named and (has(s("acknowledgements")) or has(s("funding"))){heading(numbering:none)[Acknowledgements];s("acknowledgements");s("funding")}
  declarations()
  appendix()
  if mode!="complete" and has(s("supplement")){block([Supplementary material is supplied separately.])}
  refs()
  if mode=="complete"{sec("supplement",[Supplementary material])}
}
