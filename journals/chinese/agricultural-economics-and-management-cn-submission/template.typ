#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:22mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:34%,stroke:.5pt),clearance:6pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let row(c,fs:11pt,face:zh-serif,where:left,pitch:17pt,gap:3pt,inset:0pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),sticky:sticky,{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    for (k,l) in (("funding","*项目来源"),("author_profile","作者简介"),("corresponding","通信作者"),("contact_address","联系方式")){
      if has(get(k)){notes.push([#strong[#l：]#get(k)])}
    }
    for a in authors.filter(a=>has(a.at("email",default:""))){notes.push([#a.name　电子邮箱：#a.email])}
  }
  let note-body=if notes.len()>0{
    line(length:38%,stroke:.5pt)
    for n in notes{row(n,fs:9pt,pitch:13pt,gap:1pt,inset:9pt)}
  }
  let front={
    row([#meta.title#if not meta.is_blind and has(get("funding")){super("*")}],fs:21pt,face:zh-kai,where:center,pitch:29pt,gap:8pt,weight:"bold",sticky:true)
    if has(get("subtitle")){row([——#get("subtitle")],fs:15pt,face:zh-kai,where:center,pitch:22pt,gap:4pt,sticky:true)}
    row(names(),fs:13pt,face:zh-kai,where:center,pitch:20pt,gap:7pt,sticky:true)
    if has(address()){row([(#address())],fs:10pt,where:center,pitch:15pt,gap:3pt)}
    if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],fs:11.5pt,face:zh-kai,pitch:18pt,gap:6pt,inset:17pt)}
    if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],fs:11.5pt,face:zh-kai,pitch:18pt,gap:3pt,inset:17pt)}
    if has(get("classification")) or has(get("document_code")){
      row([#if has(get("classification")){[#strong[中图分类号：]#get("classification")　　]}#if has(get("document_code")){[#strong[文献标志码：]#get("document_code")]}],fs:10pt,inset:17pt)
    }
  }
  context{
    if notes.len()>0 and measure(note-body,width:482pt).height < 145pt{
      place(bottom,float:true,clearance:8pt,note-body)
      front
    }else{front;note-body}
  }
  set heading(numbering:(..n)=>{
    let ns=n.pos()
    if ns.len()==1{numbering("一、",ns.last())}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-kai,size:15pt,top-edge:15pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>align(center,h)
  show heading.where(level:2):h=>block(width:100%,sticky:true,inset:(left:2em),h)
  show heading.where(level:3):h=>block(width:100%,sticky:true,inset:(left:2em),h)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:12pt,pitch:18pt)}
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
  if has(slot("appendix")){render-appendix(slot("appendix"), bare:{heading(numbering:none)[附录]})}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:9pt,below:5pt,sticky:true,text(font:zh-kai,size:11pt,weight:"bold")[参考文献])
    render-bib(slot("bibliography"),size:10pt,leading:5pt,hanging-indent:1.5em)
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    let final-summary={
    row(get("title_en"),fs:16pt,face:latin-serif,where:center,weight:"bold",pitch:23pt,gap:8pt,sticky:true)
    row(names(en:true),fs:12pt,face:latin-serif,where:center,pitch:18pt,gap:5pt,sticky:true)
    if has(address(en:true)){row([(#address(en:true))],fs:10pt,face:latin-serif,where:center,pitch:15pt,gap:4pt)}
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],fs:11pt,face:latin-serif,pitch:17pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:11pt,face:latin-serif,pitch:17pt)}
    }
    context{
      if measure(final-summary,width:481.9pt).height < 160pt{
        block(width:100%,breakable:false,final-summary)
      }else{final-summary}
    }
  }
}
