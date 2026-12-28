#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"), ("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has)
  let units=authors.map(unit).flatten().dedup()
  let circ(n)=if n<=20{str.from-unicode(0x245f+n)}else{str(n)}
  let ids(a)=unit(a).map(n=>circ(units.position(x=>x==n)+1)).dedup()
  let display-notes=not meta.is_blind and ("funding","funding_en","author_bio","corresponding").any(k=>has(get(k)))
  let cor(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(gap:3pt,clearance:9pt,separator:line(length:35%,stroke:.5pt))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,fs:12pt,face:zh-serif,weight:"regular")=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    align(left,c)
  })
  row([
    #meta.title
    #if display-notes{
      footnote(numbering:"*",{
        let notes=()
        if has(get("funding")){notes.push([基金项目：#get("funding")])}
        if has(get("funding_en")){notes.push(text(font:latin-serif,get("funding_en")))}
        if has(get("author_bio")){notes.push([第一作者简介：#get("author_bio")])}
        if has(get("corresponding")){notes.push([通讯作者简介：#get("corresponding")])}
        notes.join(linebreak())
      })
    }
  ],fs:20pt,face:zh-strong,weight:"bold")
  set footnote(numbering:n=>str(n - if display-notes{1}else{0}))
  if authors.len()>0{
    row(authors.map(a=>[#a.name#super(ids(a).join())#if cor(a){super[\*]}]).join(h(1em)),face:zh-fangsong,fs:14pt)
    for (i,u) in units.enumerate(){row([（#circ(i+1)#u）],fs:10.5pt)}
  }
  if has(slot("abstract")){row([#text(font:zh-strong)[摘　要　]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词　]#meta.keywords_list.join("；")],fs:11pt)}
  if has(get("classification")){row([中图分类号：#get("classification")],fs:10.5pt)}
  if has(get("title_en")){row(upper(get("title_en")),face:latin-serif,fs:14pt,weight:"bold")}
  let ea=authors.filter(a=>has(a.at("name_en",default:"")))
  if ea.len()>0{
    row(ea.map(a=>[#a.name_en#super(ids(a).join())#if cor(a){super[\*]}]).join(h(1em)),face:latin-serif)
  }
  for (i,u) in units.enumerate(){
    let v=authors.map(a=>a.affiliation_list).flatten().find(x=>x.name==u and has(x.at("name_en",default:"")))
    if v!=none{row([(#circ(i+1) #v.name_en)],face:latin-serif,fs:10.5pt)}
  }
  if has(slot("abstract-en")){row([#strong[Abstract] #h(.5em)#slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words] #h(.5em)#meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  let heading-num(..ns)={
    let a=ns.pos()
    ((a.first()-1,)+a.slice(1)).map(str).join(".")
  }
  set heading(numbering:heading-num)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,top-edge:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:11pt)}
  for (k,n) in (("contributions","作者贡献声明"),("conflict","利益冲突声明"),("availability","数据可用性声明"),("aigc","生成式人工智能使用声明"),("ethics","伦理声明")){
    if has(get(k)) and (k!="contributions" or not meta.is_blind){row([#n：#get(k)],fs:11pt)}
  }
  if has(slot("bib_manual")) or has(slot("bibliography")){
    align(center,heading(numbering:none)[参考文献])
    let entries=slots.at("bib_entries",default:())
    if entries.len()==0{slot("bib_manual")}
    else{
      if has(slot("bib_manual")){slot("bib_manual")}
      let group(e)=if e.lang.starts-with("zh"){3}else if e.lang.starts-with("ja"){1}else if e.lang.starts-with("ru"){2}else if e.lang.starts-with("en") or e.lang==""{0}else{4}
      let grouped=range(5).map(g=>entries.filter(e=>group(e)==g)).flatten()
      set text(size:10.5pt)
      oni-bib-default(mode:"hanging",entries:grouped,leading:5pt,entry-spacing:5pt,hanging-indent:2em)
    }
  }
  if has(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
