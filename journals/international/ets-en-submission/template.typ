#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[])
  let mode=g("output")
  let print-title=mode in ("preview","title-page")
  let print-paper=mode!="title-page"
  let final=mode=="accepted"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let cor=g("corresponding_author")
  let value(k,n,default:"")={
    let p=g(k).split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),""))).find(p=>p.len()==2 and p.first()==n)
    if p==none{default}else{p.last()}
  }
  let units(a)=a.affiliation_list.map(u=>if present(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(present).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:0pt,leading:1.55pt,spacing:13.1pt,justify:true)
  let row(c,size:10pt,a:left,above:0pt,below:0pt,keep:false,lead:1.55pt)=block(width:100%,above:above,below:below,sticky:keep,{
    set text(size:size)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(a,c)
  })
  let head(c,i)=row(strong(c),size:if i==1{12pt}else{10pt},above:if i==1{23.5pt}else{13.1pt},below:13.5pt,keep:true)
  let wordmark(c)=row(strong(c),size:14pt,a:center,above:0pt,below:0pt,keep:true,lead:1.9pt)
  let author-block(a,full:false)={
    let email=value("author_emails",a.name,default:a.at("email",default:""))
    let job=value("author_positions",a.name)
    let adr=value("author_addresses",a.name)
    let phone=value("author_phones",a.name)
    let fax=value("author_faxes",a.name)
    row([#strong(a.name)#if a.name==cor{[ (corresponding author)]}],a:center,above:if full{7pt}else{3pt},keep:true)
    if full and present(job){row(job,a:center,keep:true)}
    for u in units(a){row(u,a:center,keep:true)}
    if present(email){row(email,a:center)}
    if full and present(adr){row(adr,a:center)}
    if full and present(phone){row([Telephone: #phone],a:center)}
    if full and present(fax){row([Fax: #fax],a:center)}
  }
  let abstract-c()=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,leading:1.55pt,spacing:13.1pt,justify:true)
    [#strong([ABSTRACT:]) #emph(s("abstract"))]
  })
  let objects(c,num:"1")={
    set figure(gap:3.8pt)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:num)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:num)
    show figure:set figure.caption(position:top)
    show figure.where(kind:image):f=>context{
      let gap=text.size+par.leading
      if f.placement==none{block(above:gap,below:gap,f)}
      else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
    }
    show figure.where(kind:table):set block(breakable:true)
    show figure.where(kind:table):f=>{
      if f.caption!=none {block(width:100%,sticky:true,below:f.gap,f.caption)}
      set align(center)
      show block:set block(breakable:true)
      f.body
    }
    show figure.caption:x=>block(width:100%,sticky:x.kind==table,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
      align(center,[#emph([#x.supplement #x.counter.display(x.numbering).]) #x.body])
    })
    set table(align:left+top,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none},inset:(x:4pt,y:1.5pt))
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
    show quote.where(block:true):q=>block(width:100%,inset:(left:17.86pt),above:11.55pt,below:11.55pt,q.body)
    c
  }
  let page-for(c,front:false)={
    let marker=label(if front{"ets-title-start"}else{"ets-paper-start"})
    page(paper:"a4",margin:25mm,header-ascent:24.92pt,footer-descent:3.17pt,header:context{
      if not front and here().page()==locate(marker).page(){
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
        if final{[Educational Technology & Society]}else{[Do not touch this during review process. Educational Technology & Society]}
        line(length:100%,stroke:.65pt+black)
      }
    },footer:context{
      align(right+top,text(size:9pt,emph(str(counter(page).get().first()))))
    },{[#metadata(none)#marker];c})
  }
  if print-title{
    page-for({
      row(strong([Title Page]),size:12pt,a:center,below:13pt,keep:true)
      wordmark(meta.title)
      for a in people{author-block(a,full:true)}
      if present(s("abstract")){v(23.1pt);abstract-c()}
      if present(s("acknowledgements")){head([Acknowledgments],1);s("acknowledgements")}
    },front:true)
  }
  if print-paper{
    page-for({
      wordmark(meta.title)
      if named{
        v(11.55pt)
        for p in people{author-block(p)}
        v(12pt)
      }else if present(s("abstract")){v(60.1pt)}
      if present(s("abstract")){abstract-c()}
      if meta.keywords_list.len()>0{
        row([#strong([Keywords:]) #meta.keywords_list.join(", ")],above:13.1pt,below:10.85pt)
      }
      set heading(numbering:"1.1.1.")
      show heading:k=>context{
        let n=if k.numbering==none{[]}else{numbering(k.numbering,..counter(heading).at(k.location()))}
        if k.depth < 3{head([#n #k.body],k.depth)}else{text(size:10pt,weight:"bold",style:"italic")[#n #k.body.] + h(.35em)}
      }
      if present(s("body")){objects(oni-run-in-headings(s("body"),levels:range(3,11)))}
      if named and mode!="preview" and present(s("acknowledgements")){head([Acknowledgments],1);s("acknowledgements")}
      if present(g("ai_disclosure")){head([Declaration on Generative Artificial Intelligence],1);g("ai_disclosure");parbreak()}
      if slots.at("bib_entries",default:()).len()>0 or present(s("bibliography")){
        head([References],1)
        render-bib(s("bibliography"),size:9pt,leading:3.3pt,hanging-indent:0pt,entry-spacing:9.3pt)
      }
      if present(s("appendix")){
        let a=s("appendix")
        let count=a.fields().at("children",default:(a,)).filter(x=>x.func()==heading and x.depth==1).len()
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        let app-object(n)=[#numbering("A",calc.max(1,counter(heading).get().at(0,default:1)))#n]
        show figure.where(kind:image):set figure(numbering:app-object)
        show figure.where(kind:table):set figure(numbering:app-object)
        show heading.where(level:1):it=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          it
        }
        if count<=1 {
          head([Appendix],1)
          set heading(numbering:none)
          objects(oni-run-in-headings(a,levels:range(3,11)),num:app-object)
        } else {
          let app-num(..n)={
            let ns=n.pos()
            if ns.len()==1 {[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
          }
          set heading(numbering:app-num,supplement:[Appendix])
          objects(oni-run-in-headings(a,levels:range(3,11)),num:app-object)
        }
      }
    })
  }
}
