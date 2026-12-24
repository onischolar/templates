#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let sl(k)=slots.at(k,default:[])
  let ok(x)=x not in (none,[], "",[ ])
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let idx(u)=str(units.position(x=>x==u)+1)
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let row(c,fs:10.5pt,pitch:23.4pt,font:zh-serif,weight:"regular",at:left,above:0pt,below:0pt,style:"normal")=if ok(c){
    block(width:100%,breakable:true,above:above,below:below,{
      set text(font:font,size:fs,weight:weight,style:style,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:at==left)
      align(at,c)
    })
  }
  let pair(label,k,en:false,private:false)=if ok(get(k)) and (not private or named){
    row([#strong(label)#get(k)],font:if en{latin-serif}else{zh-serif})
  }
  let byline(en:false)={
    let names=authors.map(a=>{
      let n=a.at(if en{"name_en"}else{"name"},default:"")
      let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(idx)
      if ok(n){[#n#if units.len()>1 and ns.len()>0{super(ns.join(","))}]}
    }).filter(ok).join(if en{", "}else{[　]})
    row(names,font:if en{latin-serif}else{zh-serif})
    for u in units.filter(u=>not en or translated(u)!=none){
      row([#if units.len()>1{[#idx(u). ]}#if en{translated(u).name_en}else{u}],fs:10pt,pitch:20pt,font:if en{latin-serif}else{zh-serif},style:if en{"italic"}else{"normal"})
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  show link:set text(fill:black)
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  let have-identity=named and (authors.len()>0 or ("correspondence","funding","contributions","conflict","registration").map(get).any(ok))
  // Journal requires the general article information on a separate title page.
  row(meta.title,fs:16pt,pitch:27.6pt,font:zh-strong,weight:"bold",below:10.5pt)
  if have-identity{
    byline()
    pair([通信作者：],"correspondence",private:true)
    row(get("title_en"),fs:14pt,pitch:25pt,font:latin-serif,weight:"bold",above:10.5pt)
    byline(en:true)
    pair([Corresponding author: ],"correspondence_en",en:true,private:true)
    pair([支持来源：],"funding",private:true)
    pair([Funding and support: ],"funding_en",en:true,private:true)
    pair([作者贡献声明：],"contributions",private:true)
    pair([利益冲突声明：],"conflict",private:true)
    pair([临床试验注册：],"registration")
    pair([Trial registration: ],"registration_en",en:true)
    pagebreak(weak:true)
    row(meta.title,fs:16pt,pitch:27.6pt,font:zh-strong,weight:"bold",below:10.5pt)
  }
  let abstract(en:false)={
    let keys=("objective","methods","results","conclusions")
    let labels=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let parts=keys.zip(labels).map(((k,label))=>{
      let c=sl("abstract-"+(if en{"en"}else{"zh"})+"-"+k)
      if ok(c){[#strong(label)#h(.5em)#c]}
    }).filter(ok)
    let body=if parts.len()>0{parts.join([　])}else{sl(if en{"abstract-en"}else{"abstract"})}
    if ok(body){row([#strong(if en{[【Abstract】]}else{[【摘要】]}) #body],font:if en{latin-serif}else{zh-serif})}
  }
  abstract()
  pair([临床试验注册：],"registration")
  if meta.keywords_list.len()>0{row([#strong[【关键词】] #meta.keywords_list.join("；")])}
  row(get("title_en"),fs:14pt,pitch:25pt,font:latin-serif,weight:"bold",above:10.5pt)
  abstract(en:true)
  pair([Trial registration: ],"registration_en",en:true)
  if meta.keywords_en_list.len()>0{row([#strong[【Key words】] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  let body=sl("body")
  let first=body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)
  let no-intro=first!=none and first.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..ns)=>{
    let ns=ns.pos()
    if ns.len()==1{[]}
    else if ns.len()==2{numbering("一、",ns.last())}
    else if ns.len()==3{numbering("（一）",ns.last())}
    else{numbering("1.",ns.last())}
  })
  show heading:it=>context{
    if not (no-intro and it.depth==1 and it.body==first.body){
      let number=if it.numbering==none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
      block(sticky:true,above:8pt,below:8pt,row([#if number!=[]{number;h(.4em)}#it.body],fs:if it.depth==1{12pt}else{10.5pt},font:zh-strong,weight:"bold",at:if it.depth==1{center}else{left}))
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure:set block(above:10.5pt,below:10.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(stroke:none,align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not h.children.any(x=>x.func()==table.hline or x.func()==table.vline) and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline){
      table(columns:t.columns,align:t.at("align",default:left+top),inset:t.at("inset",default:(x:3pt,y:2.5pt)),stroke:none,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show:oni-caption-en-above
  pair([伦理审批：],"ethics",private:true)
  pair([知情同意：],"consent",private:true)
  body
  if ok(sl("appendix")){heading(numbering:none)[附录];sl("appendix")}
  if named and ok(sl("acknowledgements")){row([#strong[致谢：]#sl("acknowledgements")])}
  if ok(sl("bibliography")){
    block(sticky:true,row([参考文献],fs:12pt,pitch:20pt,font:zh-strong,weight:"bold",at:center,above:10.5pt,below:5pt))
    render-bib(sl("bibliography"),size:9pt,leading:5pt)
  }
}
