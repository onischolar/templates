#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if en and meta.lang_code=="en" and not has(n){n=a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or meta.lang_code=="en" or eng(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or meta.lang_code=="en" or eng(u)!=none).map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en and eng(u)!=none{eng(u).name_en}else{u}
    ])
    if rows.len()>0{[#if en{[(#rows.join("; "))]}else{[（#rows.join("；")）]}]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:27mm),numbering:"1",number-align:center,header:context{
    if counter(page).get().first()>1 and has(p("running_title")){
      set text(font:if en{latin-serif}else{zh-serif},size:9pt)
      align(center,p("running_title"))
      line(length:100%,stroke:.5pt)
    }
  })
  set text(font:if en{latin-serif}else{zh-serif},size:11pt,lang:if en{"en"}else{"zh"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,size:11pt,font:if en{latin-serif}else{zh-serif},bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:5pt,below:5pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,16pt - size),spacing:5pt,justify:a==left)
      align(a,c)
    })
  }
  row(meta.title,size:18pt,font:if en{latin-serif}else{zh-strong},bold:true,a:center,sticky:true)
  row(names(en:en),size:12pt,a:center,sticky:true)
  row(addresses(en:en),size:10pt,a:center,sticky:true)
  show footnote.entry:set text(font:if en{latin-serif}else{zh-serif},size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}: #a.email])
  if not meta.is_blind and (has(p("funding")) or has(p("received")) or has(p("correspondence")) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("received")){[#if en{[Received: ]}else{[收稿日期：]}#p("received")];parbreak()}
      if has(p("funding")){[#if en{[Supported by: ]}else{[基金项目：]}#p("funding")];parbreak()}
      if emails.len()>0 or has(p("correspondence")){[E-mail: #emails.join("; ") #p("correspondence")]}
    })
    counter(footnote).update(0)
  }
  let primary=s("abstract")
  let secondary=s("abstract-en")
  let abs=if en and has(secondary){secondary}else{primary}
  let kw=if en and meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}
  if has(abs){row([#strong[#if en{[Abstract: ]}else{[摘要：]}]#abs])}
  if kw.len()>0{row([#strong[#if en{[Keywords: ]}else{[关键词：]}]#kw.join(if en{"; "}else{"；"})])}
  if has(p("msc")){row([#strong[MSC(2020)#if not en{[ 主题分类：]}else{[: ]}]#p("msc")])}
  if has(p("clc")){row([#strong[#if en{[CLC: ]}else{[中图分类：]}]#p("clc")])}
  if has(p("document_code")){row([#strong[#if en{[Document code: ]}else{[文献标识码：]}]#p("document_code")])}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(font:if en{latin-serif}else{zh-strong},size:13pt,weight:"bold")
  show heading.where(level:2):set text(font:if en{latin-serif}else{zh-strong},size:11pt,weight:"bold")
  show heading:it=>{
    block(width:100%,sticky:true,align(left,[
      #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
      #it.body
    ]))
    if it.level==1{
      for kind in ("theorem","lemma","proposition","corollary","definition","example","remark"){
        counter(figure.where(kind:kind)).update(0)
      }
    }
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark")):set figure(numbering:n=>[#counter(heading).get().first().#n])
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5pt,below:5pt)
  show figure.caption:set text(font:if en{latin-serif}else{zh-serif},size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:if en{[Equation]}else{[式]})
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[#if en{[Acknowledgements: ]}else{[致谢：]}]#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if has(manual) or refs.len()>0{
    row(if en{[References]}else{[参考文献]},font:if en{latin-serif}else{zh-strong},bold:true,sticky:true)
    if has(manual){render-bib(manual,size:9pt,leading:5pt,hanging-indent:1.5em)}
    let labels=refs.map(e=>(..e,label:[\[#e.index\]],body:if e.lang=="zh"{[#e.body (in Chinese)]}else{e.body}))
    if labels.len()>0{render-bib(oni-bib-default(mode:"hanging",entries:labels),size:9pt,leading:5pt,hanging-indent:1.5em)}
  }
  if not en{
    row(p("title_en"),font:latin-serif,size:16pt,bold:true,a:center,sticky:true)
    row(names(en:true),font:latin-serif,size:11pt,a:center,sticky:true)
    row(addresses(en:true),font:latin-serif,size:10pt,a:center,sticky:true)
    if has(secondary){row([#strong[Abstract: ]#secondary],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }else if has(p("title_zh")){
    row(p("title_zh"),font:zh-strong,size:16pt,bold:true,a:center,sticky:true)
    row(names(),font:zh-serif,a:center,sticky:true)
    row(addresses(),font:zh-serif,size:10pt,a:center,sticky:true)
    if has(secondary) and has(primary){row([#strong[摘要：]#primary],font:zh-serif)}
    if meta.keywords_en_list.len()>0 and meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],font:zh-serif)}
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if en{"Appendix "}else{"附录 "}) + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:if en{[Section]}else{[节]})
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:if en{[Equation]}else{[式]})
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none,if en{[Appendix]}else{[附录]})}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")){render-appendix(s("appendix"))}
}
