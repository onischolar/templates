#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let listed=a.affiliation_list.filter(u=>not en or records.any(r=>r.name==u.name and r.at("name_en",default:"") not in (none,"")))
    let ix=listed.map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if ix.len()>0{super(ix.join(","))}]
  }).join(if en{[, ]}else{[，]})
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"") not in (none,""))
    let name=if en{if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#(i+1). #name]}
  }).filter(x=>x!=none).join(if en{[; ]}else{[；]})
  let size=10.5pt
  let pitch=15.5pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:27mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let nfmt(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[(#i)]}
  }
  set heading(numbering:nfmt)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,pad(left:2em,text(font:if h.level==1{zh-sans}else if h.level==2{zh-kai}else{zh-serif},weight:if h.level==1{"bold"}else{"regular"},size:if h.level<=2{12pt}else{size},[#n#h.body])))
    })
  }
  set footnote.entry(separator:line(length:30%,stroke:.4pt),gap:4pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let centered(c,font:zh-serif,size:size,weight:"regular",gap:lead)=block(width:100%,sticky:true,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead,justify:false)
    c
  }))
  let field(label,value)=if value not in ("",none,[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#value]
    })
  }
  centered(meta.title,size:14pt,weight:"bold",gap:pitch)
  if g("subtitle")!=""{centered([——#g("subtitle")],size:12pt)}
  if authors.len()>0{
    centered(names(),size:12pt)
    if units.len()>0{centered([（#unit-line()）],size:10.5pt)}
  }
  if has("abstract") or meta.keywords_list.len()>0 or g("classification")!="" or g("document_code")!=""{
    block(width:100%,above:pitch,below:pitch,{
      set text(font:zh-kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt)
      if has("abstract"){[#text(font:zh-sans,weight:"bold")[摘　要：]#s("abstract")];parbreak()}
      if meta.keywords_list.len()>0{[#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")];parbreak()}
      if g("classification")!="" or g("document_code")!=""{
        set text(font:zh-serif)
        if g("classification")!=""{[#text(font:zh-sans,weight:"bold")[中图分类号：]#g("classification")]}
        if g("classification")!="" and g("document_code")!=""{h(2em)}
        if g("document_code")!=""{[#text(font:zh-sans,weight:"bold")[文献标识码：]#g("document_code")]}
      }
    })
  }
  if not meta.is_blind{
    let info=authors.map(a=>[
      #a.name#if g("corresponding_author")==a.name{[（通讯作者）]}
      #if a.affiliation_list.len()>0{[，#a.affiliation_list.map(u=>u.name).dedup().join("、")]}
      #if a.at("email",default:"") not in (none,""){[，#a.email]}
    ]).join("；")
    let notes=(
      if g("funding")!=""{[#strong[基金项目：]#g("funding")]},
      if g("author_bio")!=""{[#strong[作者简介：]#g("author_bio")#if g("corresponding_author")!=""{[；通讯作者：#g("corresponding_author")] }]},
      if g("author_bio")=="" and authors.len()>0{[#strong[作者简介：]#info]},
      if has("acknowledgements"){[#strong[致　谢：]#s("acknowledgements")]},
    ).filter(x=>x!=none)
    if notes.len()>0{
      footnote(numbering:n=>[],notes.join(linebreak()))
      counter(footnote).update(0)
    }
  }
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(align:left + top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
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
  if has("appendix"){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,text(font:zh-sans,size:11pt,weight:"bold")[参考文献：])
    render-bib(s("bibliography"),size:9pt,leading:5pt,hanging-indent:2em)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0 or g("jel_codes")!=""{
    if g("title_en")!=""{centered(g("title_en"),font:latin-serif,size:12pt,weight:"bold",gap:pitch)}
    if authors.len()>0{
      let native=names(en:true)
      let eng-names=if native not in (none,"",[]){native}else{g("author_names_en")}
      if eng-names not in ("",none,[]){centered(emph(eng-names),font:latin-serif,size:10.5pt)}
      let eng-units=unit-line(en:true)
      if eng-units not in (none,"",[]){centered([(#eng-units)],font:latin-serif,size:10.5pt)}
    }
    set text(font:latin-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
    field([JEL Classification: ],g("jel_codes"))
  }
}
