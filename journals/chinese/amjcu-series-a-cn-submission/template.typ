#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let song=zh-serif
  let kai=zh-kai+latin-serif
  let hei=zh-sans
  let volume=get("volume")
  let issue=get("issue")
  let year=get("year")
  let short=get("short_title")
  let run-title=if short!=""{short}else{meta.title.clusters().slice(0,calc.min(22,meta.title.clusters().len())).join()}
  let first=authors.at(0,default:(:)).at("name",default:"")
  let running=context{
    set text(font:song,size:9pt)
    let n=counter(page).get().first()
    if n==1{
      [高校应用数学学报投稿稿件]
      if year!="" or volume!=""{linebreak();[ #year#if year!="" and volume!=""{[, ]}#volume#if volume!=""{[:]}]}
    }else{
      let even=calc.rem(n,2)==0
      grid(columns:(18mm,1fr,18mm),
        if even{str(n)}else{[]},
        align(center,text(font:kai,if even{"高 校 应 用 数 学 学 报"}else{[#if first!=""{first;if authors.len()>1{[等]};[: ]}#run-title]})),
        align(right,if even{[#if volume!=""{[第#volume 卷]}#if issue!=""{[第#issue 期]}]}else{str(n)}))
      line(length:100%,stroke:.4pt)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:32.5mm,top:44.5mm,bottom:47.5mm),header:running,header-ascent:9mm,numbering:none)
  set text(font:latin-serif+zh-serif,lang:"zh",size:10pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:21pt,all:true),leading:5pt,spacing:5pt,justify:true)
  let flat(c)=block(breakable:true,{set par(first-line-indent:0pt);c})
  let logo-label(label,value)=[#text(font:hei,weight:"bold",label)#value]
  let units-in(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if key=="affiliation"{"name"}else{"name_en"},default:""))
  let belongs(a)=units-in(a,"affiliation").dedup()
  let units=authors.map(belongs).flatten().dedup()
  let people(en:false)={
    let name=if en{"name_en"}else{"name"}
    let have=authors.filter(a=>a.at(name,default:"")!="")
    let visible=units.enumerate().map(((i,u))=>{
      let alt=have.map(a=>{
        let j=belongs(a).position(v=>v==u)
        if j!=none{units-in(a,"affiliation_en").at(j,default:"")}else{""}
      }).find(v=>v!="")
      let line=if not en{u}else if alt!=none{alt}else{""}
      (i,line)
    }).filter(x=>x.at(1)!="")
    if have.len()>0{
      let names=have.map(a=>{
        let ids=belongs(a).map(u=>str(units.position(x=>x==u)+1)).join(", ")
        [#a.at(name)#if ids!=""{super(ids)}]
      })
      align(center,flat(text(font:if en{latin-serif}else{zh-fangsong},size:12pt,names.join(if en{[, ]}else{[,　]}))))
    }
    if visible.len()>0{
      v(3mm)
      align(center,flat(text(font:if en{latin-serif}else{kai},size:9pt,[(#visible.map(((i,u))=>[#(i+1). #u]).join([; #linebreak()]))])))
    }
  }
  v(5mm)
  align(center,flat(text(font:song,size:20pt,meta.title)))
  v(4mm);people();v(3mm)
  let items=((label:[中图分类号: ],value:get("clc")),(label:[文献标识码: ],value:get("document_code")),(label:[文章编号: ],value:get("article_number")))
  align(center,block(width:130mm,{
    set text(font:kai);set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
    if "abstract" in slots{logo-label([摘　要: ],slots.abstract);parbreak()}
    if meta.keywords_list.len()>0{logo-label([关键词: ],meta.keywords_list.join("; "));parbreak()}
    for it in items{if it.value!=""{logo-label(it.label,it.value);h(7pt)}}
  }))
  let foots=([#if get("received")!=""{[收稿日期: #get("received")]}],
    [#if not meta.is_blind and get("funding")!=""{[基金项目: #get("funding")]}]).filter(x=>x!=[])
  for f in foots{footnote(numbering:n=>none,f)}
  show footnote.entry:set text(size:8pt)
  show regex("[!-~]{52,}"):it=>it.text.clusters().chunks(11).map(x=>x.join("")).join(sym.zws)
  set heading(numbering:(..n)=>{
    let p=n.pos()
    if p.len()==1{[§#p.first()]}else{numbering("1.1",..p)}
  })
  show heading.where(depth:1): set align(center)
  show heading.where(depth:1): set text(font:song,size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show heading.where(depth:1):it=>{counter(math.equation).update(0);it}
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true):set block(above:2pt,below:2pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set par(first-line-indent:0pt)
  slots.body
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
  if "appendix" in slots{render-appendix(slots.appendix, bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and "acknowledgements" in slots{heading(numbering:none)[致谢];slots.acknowledgements}
  if slots.bibliography!=none{
    v(10mm)
    block(sticky:true,{flat(text(font:hei,size:9pt,weight:"bold",[参考文献: ]))})
    align(center,block(width:137mm,render-bib(slots.bibliography,size:9pt,leading:2.5pt,entry-spacing:2pt,hanging-indent:7mm)))
  }
  if get("title_en")!="" or "abstract-en" in slots{
    v(6mm)
    set text(font:latin-serif,lang:"en")
    block(sticky:true,width:100%,above:0pt,below:0pt,{
      if get("title_en")!=""{align(center,flat(text(size:15pt,weight:"bold",get("title_en"))))}
      people(en:true)
      v(4pt)
    })
    if "abstract-en" in slots{block(sticky:meta.keywords_en_list.len()>0 or get("msc_2000")!="",above:0pt,below:0pt,flat([#strong[Abstract: ]#slots.at("abstract-en")]))}
    if meta.keywords_en_list.len()>0{block(sticky:get("msc_2000")!="",above:0pt,below:0pt,flat([#strong[Keywords: ]#meta.keywords_en_list.join("; ")]))}
    if get("msc_2000")!=""{flat([#strong[MR Subject Classification: ]#get("msc_2000")])}
  }
}
