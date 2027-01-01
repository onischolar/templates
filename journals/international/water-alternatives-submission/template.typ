#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:14.2pt))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let typ=g("article_type",d:"article")
  set document(title:g("title"),author:authors.map(a=>a.name))
  let head(cover:false)=pdf.artifact(block(width:100%,below:1pt,stroke:(bottom:.75pt),inset:(bottom:2pt),text(font:("Arial",)+latin-sans,size:11pt,if cover{align(center,[COVER PAGE [Not communicated to reviewers]])}else{align(left,[Water Alternatives #h(1fr) #emph[Submission template]])})))
  set page(paper:"a4",margin:(x:70.9pt,y:65.2pt),numbering:"1",number-align:bottom+center,header-ascent:29.75pt,header:head())
  set text(font:("Verdana",)+latin-sans,size:11pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.2pt,spacing:12pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set block(width:100%,above:18pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:11pt,weight:"regular")
  show heading.where(level:1):set text(size:12.5pt,weight:"bold")
  show heading.where(level:1):h=>smallcaps(h)
  show heading.where(level:2):set text(size:11.5pt,weight:"bold")
  show heading.where(level:3):set text(size:11.5pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:11pt,style:"italic")
  show quote:set text(size:10.5pt)
  set figure(gap:6pt)
  set figure.caption(position:top)
  show figure.caption:c=>context{
    let width=if c.kind==table{38.25pt}else{42.55pt}
    if c.numbering!=none{
      block(width:100%,above:12pt,below:if c.kind==table{3pt}else{6pt},sticky:true,
        grid(columns:(width,1fr),column-gutter:0pt,align(left,[#c.supplement #c.counter.display(c.numbering).]),align(left,c.body)))
    }else{block(width:100%,sticky:true,align(left,c.body))}
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.2pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title-block()=if has(g("title")){block(width:100%,above:24pt,below:30pt,sticky:true,align(center,text(size:14pt,weight:"bold",g("title"))))}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let identity()={
    if not named{return}
    if authors.len()>0{align(center,authors.map(a=>a.name).join(", "))}
    for a in authors{
      block(width:100%,above:12pt,sticky:true,strong(a.name))
      if has(aff(a)){block(aff(a))}
      for (label,value) in (("Department",a.at("department",default:"")),("City, Country",a.at("location",default:"")),("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){
        if has(value){block([#label: #value])}
      }
    }
    if has(g("author_positions")){block([Positions: #g("author_positions")])}
    sect("Author note","author-note")
  }
  let cover()={
    title-block()
    identity()
    if named{
      if available("acknowledgements"){block(width:100%,above:18pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",[Acknowledgements]));s("acknowledgements")}
      sect("Funding","funding")
      sect("Competing interests","conflicts")
      block(width:100%,above:18pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",[AI use declaration]))
      if available("ai-declaration"){s("ai-declaration")}
    }
  }
  let cover-page()={
    set page(header:head(cover:true),background:pdf.artifact(align(center+horizon,rect(width:210mm - 48pt,height:297mm - 48pt,stroke:.5pt+rgb("#0000FF")))))
    cover()
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    if not available(key){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    if stop==none{bits.join();heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
  }
  let declarations()={
    if not named{sect("Competing interests","conflicts-blind");sect("AI use declaration","ai-declaration-blind")}
    for (label,key) in (("Ethics","ethics"),("Data availability","data-availability")){sect(label,if named{key}else{key+"-blind"})}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:3.2pt,entry-spacing:0pt,hanging-indent:36pt)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let b=s("appendix")
    let bits=b.at("children",default:(b,))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];b}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  if mode=="cover"{cover-page()}
  else if mode=="supplement"{title-block();if named{identity()};s("supplement");refs()}
  else{
    let has-main=available("body") or available("abstract") or available("appendix") or available("bibliography") or available("bib_manual")
    if named and (authors.len()>0 or ("acknowledgements","funding","conflicts","ai-declaration","author-note").any(available)){
      cover-page()
      if has-main{pagebreak(weak:true)}
    }
    if has-main or not named or authors.len()==0{
      title-block()
      if available("abstract") or (typ in ("article","viewpoint") and available("body")){
        block(width:100%,sticky:true,strong([Abstract]))
        if available("abstract"){s("abstract")}
      }
      if meta.keywords_list.len()>0{block(width:100%,sticky:true,strong([Keywords]));block(meta.keywords_list.join("; "))}
      body-with-ai();s("tables");s("figures")
      declarations();refs();appendix()
      if mode=="complete"{sect("Supplementary material","supplement")}
      else if available("supplement"){[Supplementary material is supplied separately.]}
    }
  }
}
