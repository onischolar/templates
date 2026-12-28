#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has)
  let units=authors.map(unit).flatten().dedup()
  let ids(a)=unit(a).map(n=>str(units.position(x=>x==n)+1)).dedup()
  let is-cor(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let funded=not meta.is_blind and has(get("funding"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1")
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row([#meta.title#if funded{super[\*]}],fs:20pt,face:zh-strong,weight:"bold",where:center)
  if authors.len()>0{
    row(authors.map(a=>[#a.name#if units.len()>1 or is-cor(a){
      super([#ids(a).join(",")#if is-cor(a){[\*]}])
    }]).join([，]),face:zh-kai,fs:14pt,where:center)
    if units.len()>0{
      row([（#units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join([；])）],fs:10.5pt,where:center)
    }
  }
  if has(slot("abstract")){pad(x:12pt,row([#text(font:zh-strong)[摘　要：]#slot("abstract")],fs:11pt))}
  if meta.keywords_list.len()>0{pad(x:12pt,row([#text(font:zh-strong)[关 键 词：]#meta.keywords_list.join("；")],fs:11pt))}
  if has(slot("graphical-abstract")) {
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt)
      row([图文摘要],fs:11pt,face:zh-strong,weight:"bold")
      show figure.where(kind:image):set figure(numbering:none)
      slot("graphical-abstract")
    })
    counter(figure.where(kind:image)).update(0)
  }
  if has(get("classification")){pad(x:12pt,row([中图分类号：#get("classification")],fs:10.5pt))}
  if not meta.is_blind and (funded or has(get("author_bio")) or has(get("corresponding"))){
    place(bottom,float:true,clearance:9pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      if funded{row([\* 基金项目：#get("funding")],fs:10pt)}
      if has(get("author_bio")){row([作者简介：#get("author_bio")],fs:10pt)}
      if has(get("corresponding")){row([\* 通信作者：#get("corresponding")],fs:10pt)}
    }))
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slot("body")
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
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[参考文献（References）：]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if has(get("title_en")) or has(slot("abstract-en")){pagebreak(weak:true)}
  if has(get("title_en")){row([#get("title_en")#if funded{super[\*]}],fs:15pt,face:latin-serif,weight:"bold",where:center)}
  let ea=authors.filter(a=>has(a.at("name_en",default:"")))
  if ea.len()>0{
    row(ea.map(a=>[#a.name_en#if units.len()>1 or is-cor(a){
      super([#ids(a).join(",")#if is-cor(a){[\*]}])
    }]).join([, ]),face:latin-serif,where:center)
  }
  if units.len()>0{
    let eus=units.enumerate().map(((i,u))=>{
      let v=authors.map(a=>a.affiliation_list).flatten().find(x=>x.name==u and has(x.at("name_en",default:"")))
      if v!=none{if units.len()>1{[#(i+1). #v.name_en]}else{v.name_en}}
    }).filter(has)
    if eus.len()>0{row([( #eus.join([; ]) )],face:latin-serif,fs:10.5pt,where:center)}
  }
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  if not meta.is_blind{
    if has(get("funding_en")){row([\* #strong[Foundation item:] #get("funding_en")],fs:10pt,face:latin-serif)}
    if has(get("author_bio_en")){row([#strong[First author:] #get("author_bio_en")],fs:10pt,face:latin-serif)}
    if has(get("corresponding_en")){row([\* #strong[Corresponding author:] #get("corresponding_en")],fs:10pt,face:latin-serif)}
  }
}
