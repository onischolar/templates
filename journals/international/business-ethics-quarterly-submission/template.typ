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
  let mode=g("document_part",d:"manuscript")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1): h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,upper(h.body)))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"normal")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(inset:(x:4pt,y:4pt),align:left+top,stroke:(_,y)=>if y==0{(top:.6pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let safe(k)=s(if named{k}else{k+"-blind"})
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let paired(k,label)=if has(safe(k)){heading(numbering:none,outlined:false,label);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,{set par(first-line-indent:0pt);meta.title})}
  let identity()=if named{
    for a in au{
      block(width:100%,below:8pt,{
        set par(first-line-indent:0pt)
        a.name
        if units(a).len()>0{linebreak();units(a).join("; ")}
        if has(a.at("email",default:"")){linebreak();link("mailto:"+a.email,a.email)}
        if has(a.at("address",default:"")){linebreak();a.address}
        if has(a.at("phone",default:"")){linebreak();a.phone}
        if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}
      })
    }
    if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
  }
  let declarations()={
    if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding]);sec("conflicts",[Conflicts of interest]);sec("author-contributions",[Author contributions])}
    paired("ai-declaration",[AI assistance])
    paired("data-availability",[Data availability])
  }
  let abstract-info()={
    if has(s("abstract")){block(width:100%,below:15.6pt,{set par(first-line-indent:0pt);[Abstract: ];s("abstract")})}
    if meta.keywords_list.len()>0{block(width:100%,below:15.6pt,{set par(first-line-indent:0pt);[Keywords: #meta.keywords_list.join(", ")]})}
    if mode!="accepted"{block(width:100%,{set par(first-line-indent:0pt);[Citation style: Chicago Manual of Style, 18th edition, author-date.]})}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,[APPENDIX #numbering("A",calc.max(1,counter(heading).at(h.location()).first())). #upper(h.body)]))}
    let nodes=doc.at("children",default:(doc,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,[APPENDIX A]));counter(heading).update(1);idx=1}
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
  if mode=="title-page"{title();identity();declarations();sec("excluded-reviewers",[Noneligible reviewers],allow:named);return}
  if mode=="cover-letter"{title();identity();sec("cover-letter",[Cover letter],allow:named);sec("anonymized-sources",[Anonymized sources],allow:named);return}
  if mode=="accepted"{title();identity();abstract-info()}
  else{
    abstract-info()
    if (has(s("abstract")) or meta.keywords_list.len()>0) and (has(meta.title) or has(s("body"))){pagebreak(weak:true)}
    title();identity()
  }
  let body=s("body")
  let ai-method=safe("methods-ai")
  let nodes=body.at("children",default:if has(body){(body,)}else{()})
  let initial=nodes.position(e=>e.func()==heading and e.depth==1)
  let emit(start,stop)={
    for i in range(start,stop){
      let e=nodes.at(i)
      if i==initial and e.func()==heading and (e.body in ([Introduction],[INTRODUCTION],[introduction]) or lower(e.body.at("text",default:""))=="introduction"){
        {show heading:it=>[];e}
      }else{e}
    }
  }
  if has(ai-method){
    let start=nodes.position(e=>e.func()==heading and e.depth==1 and lower(e.body.at("text",default:"")) in ("methods","materials and methods","methodology"))
    if start!=none{
      let end=nodes.enumerate().find(((i,e))=>i>start and e.func()==heading and e.depth==1)
      let stop=if end==none{nodes.len()}else{end.first()}
      emit(0,stop)
      heading(level:2)[AI use in methods];ai-method
      emit(stop,nodes.len())
    }else{emit(0,nodes.len());heading[Methods];heading(level:2)[AI use in methods];ai-method}
  }else{emit(0,nodes.len())}
  declarations()
  refs()
  s("tables");s("figures");sec("figure-legends",[Figure notes])
  appendix()
  sec("supplement",[Supplementary material])
  if named and has(s("biography")){
    if mode=="accepted"{pagebreak(weak:true);sec("biography",[Author biographies])}
    else{sec("biography",[Author biographies])}
  }
  if named and has(s("cover-letter")){block([The cover letter is submitted separately.])}
  if named and has(s("anonymized-sources")){block([Anonymized sources are supplied separately to the editor.])}
}
