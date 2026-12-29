#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{combine(s(k),s(k+"-blind"))}else{s(k+"-blind")}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let statement(k,t)=if has(safe(k)){heading(numbering:none,t);safe(k)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:1.8pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:13pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):h=>context block(width:100%,sticky:true)[#if h.numbering!=none{numbering(h.numbering,..counter(heading).get())} #upper(h.body)]
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  let plain(c)={
    if c.has("text"){return c.text}
    if c.has("children"){return c.children.map(plain).join("")}
    if c.has("body"){return plain(c.body)}
    ""
  }
  show:oni-figures.with(layout:p=>{
    let period=if p.title!=none and not plain(p.title).ends-with("."){[.]}

    let cap=block(width:100%,above:6pt,below:6pt,sticky:p.kind==table,align(left,{
      set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:true)
      text(size:11pt)[#if p.number!=none{strong(p.number);[. ]}#p.title#period]
    }))
    let notes()={
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
      if has(p.translated){block(width:100%,align(left,text(size:11pt,p.translated)))}
      if has(p.note){block(width:100%,align(left,text(size:10pt)[#p.note#if not plain(p.note).ends-with("."){[.]}]))}
    }
    if p.kind==table{cap;p.body;notes()}
    else{
      align(center,p.body)
      context align(center,block(width:calc.min(160mm,calc.max(35mm,measure(p.body,width:160mm).width)),{
        cap
        notes()
      }))
    }
    p.footnotes
  })
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:3pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)",number-align:right)
  let title(t)=if has(t){block(width:100%,above:7pt,below:7pt,sticky:true,align(center,text(size:16pt,weight:"bold",t)))}
  let people()=if named{
    for a in authors{
      block(width:100%,align(center,strong(a.name)))
      let units=a.affiliation_list.map(x=>x.name).filter(has)
      if units.len()>0{align(center,units.join("; "))}
      if has(a.at("orcid",default:"")){align(center,[ORCID: #link("https://orcid.org/"+a.orcid,a.orcid)])}
      if has(a.at("email",default:"")){align(center,a.email)}
    }
    if has(g("correspondence_address")){block(width:100%)[#strong[Correspondence address:] #g("correspondence_address")]}
  }
  let keyword-order(v)=lower(v).replace(regex("[áàâãä]"),"a").replace(regex("[éèêë]"),"e").replace(regex("[íìîï]"),"i").replace(regex("[óòôõö]"),"o").replace(regex("[úùûü]"),"u").replace("ç","c")
  let abstracts()={
    title(meta.title)
    people()
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block(width:100%,above:5pt)[#strong[Keywords:] #meta.keywords_list.sorted(key:keyword-order).join(", ")#text(".")]}
    title(g("title_pt"))
    if has(s("abstract-pt")){heading(numbering:none)[Resumo];{set text(lang:"pt");s("abstract-pt")}}
    if has(g("keywords_pt")){block(width:100%,above:5pt)[#strong[Palavras-chave:] #g("keywords_pt").split(";").sorted(key:keyword-order).join(", ")#text(".")]}
  }
    let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let chunks(c)=if not has(c){()}else{
    let out=()
    let run=[]
    for el in c.at("children",default:(c,)){
      if el.func()==parbreak or artwork-node(el){
        if has(run){out+=((body:run,art:false),);run=[]}
        if artwork-node(el){out+=((body:el,art:true),)}
      }else{run+=el}
    }
    if has(run){out+=((body:run,art:false),)}
    out
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let inline-artwork(c)=context{
    let primary=chunks(c)
    let external=("tables","figures").map(k=>chunks(s(k))).flatten()
    if external.len()==0 and not primary.any(x=>x.art){c;return}
    let records=primary+external
    let observed=query(<ambi-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<ambi-art>])}
        f
      }
      records.at(i).body
      parbreak()
    }
    for i in range(primary.len()){
      if destinations.at(i)==none{emit(i)}
      for k in range(records.len()).filter(k=>destinations.at(k)==i){emit(k)}
    }
    for i in range(primary.len(),records.len()).filter(i=>destinations.at(i)==none){emit(i)}
  }


    let appendix-items(c)=if not has(c){()}else{
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    range(calc.max(cuts.len(),1)).map(i=>{
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      (content:pieces.slice(begin,end).join(),add:cuts.len()==0)
    })
  }
  let appendix()={
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:[Appendix]))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if p.add{heading(level:1)[#[Appendix]]}
        p.content
      }
    }
  }


  let supporting()={
    if named{section("author-information",[Author information]);section("cover-letter",[Cover letter]);section("open-science",[Open Science information]);section("author-contributions",[Author contributions])}
    statement("competing-interests",[Conflicts of interest])
    statement("ethics",[Ethical approval])
    statement("ai-declaration",[Use of artificial intelligence])
  }
  let support-present=(named and ("author-information","cover-letter","open-science","author-contributions").any(k=>has(s(k)))) or ("competing-interests","ethics","ai-declaration").any(k=>has(safe(k)))
  let supplement()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    section("supplementary",[Supplementary material])
  }
  let supplement-index()=if has(s("supplementary")){
    {show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
     show figure:f=>context{pdf.artifact([#metadata((name:[#f.supplement #numbering(f.numbering,f.counter.at(f.location()).first())],title:oni-parts(f).title))<supp-art>])}
     supplement()}
    context for x in query(<supp-art>).map(m=>m.value){block(width:100%)[#strong(x.name). #x.title]}
    block(width:100%,above:5pt)[Your supplementary material is in the Supplementary material export.]
  }
  if mode=="title-page"{title(meta.title);people();title(g("title_pt"));if named{section("author-information",[Author information])}}
  else if mode=="support"{title(meta.title);supporting()}
  else if mode=="supplement"{supplement()}
  else{
    abstracts()
    if has(s("body")){pagebreak(weak:true);inline-artwork(s("body"))}
    else{inline-artwork([])}
    if has(s("conclusions")){heading[Conclusions];s("conclusions")}
    let acknowledgments=combine(if named{s("acknowledgements")}else{none},safe("funding"))
    if has(acknowledgments){heading[Acknowledgements];acknowledgments}
    if has(safe("data-availability")){heading[Data availability];safe("data-availability")}
    if has(s("bibliography")){
      heading[References]
      render-bib(slots.bibliography,size:12pt,leading:1.8pt,entry-spacing:9pt,hanging-indent:0pt)
    }
    appendix()
    section("figure-legends",[Additional figure legends])
    section("supplementary-titles",[Additional supplementary titles])
    if mode=="complete"{supplement();supporting()}
    else{
      supplement-index()
      if support-present{block(width:100%,above:5pt)[The supporting declarations are available in the Supporting declarations export.]}
    }
  }
}
