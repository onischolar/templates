#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],())
  let units=records.map(u=>u.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=15.7pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:92pt,right:100pt,top:52pt,bottom:108pt),
    header-ascent:10pt,
    header:context {
      let n=counter(page).get().first()
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
      let date=if has(g("year")){[#g("year")年 #if has(g("month")){[#g("month")月]}]}
      let vol=if has(g("volume")){[第#g("volume")卷 #if has(g("issue")){[第#g("issue")期]}]}
      if n==1{
        grid(columns:(1fr,auto,1fr),align:(left,center,right),
          date,[数理统计与管理],[],
          vol,text(font:latin-serif,size:9pt)[Journal of Applied Statistics and Management],
          if has(g("volume")){[Vol. #g("volume") #if has(g("issue")){[No. #g("issue")]}]})
      }else if calc.even(n){
        grid(columns:(auto,1fr,auto),align:(left,center,right),
          [#n],[数理统计与管理],[#vol #date])
      }else{
        grid(columns:(1fr,auto),align:(center,right),
          text(size:8pt)[#if named and authors.len()>0{[#authors.map(a=>a.name).join("、")：]}#if has(g("short_title")){g("short_title")}else{meta.title}],
          [#n])
      }
      line(length:100%,stroke:1pt)
    })
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,fs:sz,pp:pitch,font:zh-serif,weight:"regular",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,pp - fs),spacing:calc.max(2pt,pp - fs),justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(x=>x==u.name)).filter(i=>i!=none).dedup()
    [#name#if units.len()>1 and ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}]
  }).join([　])
  let address(en:false)=units.enumerate().map(((i,n))=>{
    let rec=records.find(x=>x.name==n and has(x.at("name_en",default:"")))
    let txt=if not en{n}else if rec!=none{rec.name_en}else{""}
    if has(txt){[#if units.len()>1{[#(i+1). ]}#txt]}
  }).filter(has).join(if en{[; ]}else{[；]})
  if has(g("article_number")){row([#text(font:zh-strong)[文章编号：]#g("article_number")],fs:10pt,pp:14pt)}
  v(if has(g("article_number")){43pt}else{61pt})
  row(meta.title,fs:20.5pt,pp:25pt,font:zh-strong,pos:center,below:9pt,sticky:true)
  if authors.len()>0{
    row(names(),fs:15pt,pp:20pt,pos:center,below:5pt)
    if has(address()){row([（#address()）],fs:9pt,pp:13pt,pos:center,below:11pt)}
  }
  if has(s("abstract")){pad(x:21pt,row([#text(font:zh-strong)[摘要：]#s("abstract")],fs:9pt,pp:14.1pt,font:zh-kai))}
  if meta.keywords_list.len()>0{pad(x:21pt,row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:9pt,pp:14.1pt))}
  let marks=(
    if has(g("classification")){[#text(font:zh-strong)[中图分类号：]#g("classification")]},
    if has(g("document_code")){[#text(font:zh-strong)[文献标识码：]#g("document_code")]},
  ).filter(has)
  if marks.len()>0{pad(x:21pt,row(marks.join(h(2em)),fs:9pt,pp:14.1pt))}
  if has(g("title_en")){row(g("title_en"),fs:12pt,pp:15.7pt,font:latin-serif,weight:"bold",pos:center,above:15pt,below:8pt)}
  if authors.len()>0 and has(names(en:true)){row(names(en:true),fs:10pt,pp:13pt,font:latin-serif,pos:center,below:4pt)}
  if authors.len()>0 and has(address(en:true)){row([(#address(en:true))],fs:9pt,pp:12pt,font:latin-serif,pos:center,below:7pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],fs:9pt,pp:14.1pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:9pt,pp:14.1pt,font:latin-serif)}
  let notes={
    if named and (has(g("received")) or has(g("revised"))){
      row([#if has(g("received")){[#text(font:zh-strong)[收稿日期：]#g("received")]}
        #if has(g("revised")){[　#text(font:zh-strong)[收到修改稿日期：]#g("revised")]}],fs:9pt,pp:13pt)
    }
    if named and has(g("funding")){row([#text(font:zh-strong)[基金项目：]#g("funding")],fs:9pt,pp:13pt)}
    if named and has(g("contact")){row([#text(font:zh-strong)[通信信息：]#g("contact")],fs:9pt,pp:13pt)}
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40%,stroke:.4pt),clearance:10pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(notes){footnote(numbering:n=>[],notes);counter(footnote).update(0)}
  let shift()={
    let first=query(heading.where(level:1)).first(default:none)
    if first!=none and first.body in ([引言],[绪论],[Introduction]){1}else{0}
  }
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    numbering("1.1",calc.max(0,nums.first() - shift()),..nums.slice(1))
  })
  show heading.where(level:1):h=>{counter(math.equation).update(0);h}
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:2):h=>pad(left:2em,h)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:2.5pt,y:2pt))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(0,counter(heading).get().first(default:1) - shift()),n),
    number-align:right,supplement:[式])
  s("body")
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    row([[ 参考文献 ]],font:zh-strong,fs:10.5pt,pp:15.75pt,pos:center,above:15pt,below:10pt,sticky:true)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:9pt,leading:4pt)}
      let exact=g("reference_entries").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      for e in slots.bib_entries{
        let edit=exact.find(x=>x.first()==e.key)
        let body=if edit!=none{text(edit.last())}else{e.body}
        [#block(width:100%,grid(columns:(18pt,1fr),align:left+top,
          if e.label==none{[#sym.bracket.l#e.index#sym.bracket.r]}else{e.label},body))#if e.target!=none{label(e.target)}]
      }
    }else{render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:18pt)}
  }
  if has(s("appendix")){
    row([附录],font:zh-strong,fs:10.5pt,pp:pitch,above:15pt,below:8pt)
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1")
    set math.equation(numbering:n=>numbering("(A.1)",counter(heading).get().first(default:1),n))
    s("appendix")
  }
}
