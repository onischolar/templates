#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let tokens(c)=if has(c){str(c).split().filter(has)}else{()}
  let old=tokens(m("traditional_keys"))
  let order=tokens(m("order_keys"))
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:29mm,right:29mm,top:30mm,bottom:29mm),numbering:"・1・",number-align:bottom+center,header-ascent:12pt,header:context{
    let p=counter(page).get().first()
    if p>1{
      set text(font:zh-serif,size:10pt)
      if calc.odd(p){grid(columns:(1fr,auto),column-gutter:10pt,align:(center,right),if has(m("running_title")){m("running_title")}else{meta.title},str(p))}
      else{grid(columns:(auto,1fr),column-gutter:10pt,align:(left,center),str(p),[臺　大　中　文　學　報])}
      v(2pt)
      line(length:100%,stroke:.7pt)
    }
  })
  set text(font:zh-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  let au-info={
    for a in au{
      for u in a.at("affiliation_list",default:()){if has(u.name){[#a.name　#u.name];linebreak()}}
      if has(a.at("email",default:"")){[E-mail: #a.email];linebreak()}
    }
    if has(m("author_bio")){m("author_bio");linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    if has(m("funding")){m("funding");linebreak()}
    if has(s("acknowledgements")){s("acknowledgements")}
  }
  let first-note=au.len()>0 and has(au-info)
  let second-note=au.len()>0 and has(m("author_bio_en")) and (has(m("title_en")) or has(s("abstract-en")))
  set footnote(numbering:"1")
  row(meta.title,size:18pt,weight:"bold",pos:center,above:30pt,below:24pt,sticky:true)
  if au.len()>0{
    row([#au.map(a=>a.name).join("　")#if first-note{footnote(numbering:n=>"✽",au-info)}],size:15pt,pos:center,above:18pt,below:26pt,sticky:true)
    if first-note{counter(footnote).update(n=>calc.max(0,n - 1))}
  }
  if has(s("abstract")){
    row([提　　要],size:14pt,weight:"bold",pos:center,above:12pt,below:16pt,sticky:true)
    row(s("abstract"),indent:2em)
  }
  if meta.keywords_list.len()>0{row([#strong[關鍵詞：]#meta.keywords_list.join("、")])}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    pagebreak(weak:true)
    row(m("title_en"),font:latin-serif,size:18pt,weight:"bold",pos:center,above:30pt,below:24pt,sticky:true)
    if au.len()>0{
      row([#au.map(a=>{let n=a.at("name_en",default:"");if has(n){n}else{a.name}}).join(", ")#if second-note{footnote(numbering:n=>"✽",m("author_bio_en"))}],font:latin-serif,size:14pt,pos:center,above:18pt,below:26pt,sticky:true)
      if second-note{counter(footnote).update(n=>calc.max(0,n - 1))}
    }
    if has(s("abstract-en")){
      row([Abstract],font:latin-serif,size:14pt,pos:center,above:12pt,below:16pt,sticky:true)
      row(s("abstract-en"),font:latin-serif,indent:2em)
    }
    if meta.keywords_en_list.len()>0{row([#strong(emph[Keywords: ])#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let fmt(..v)={
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","a)")
    numbering(patterns.at(calc.min(n.len() - 1,4)),n.last())
  }
  set heading(numbering:fmt)
  show heading:set text(font:zh-serif,size:14pt,weight:"bold")
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show quote.where(block:true):it=>block(width:100%,inset:(left:3em),above:6pt,below:6pt,{
    set text(font:zh-kai,size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    it.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){
    if has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
    s("body")
  }
  if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附錄 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附錄])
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
        heading(numbering:none)[附錄 A]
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
  if has(s("notes")){s("notes")}
  let entries=s("bib_entries")
  let all=if entries==none{()}else{entries.map(e=>{let copy=e;copy.insert("label",none);copy})}
  let manual=s("bib_manual")
  let is-old(e)=e.type=="classic" or e.key in old or e.id in old
  let is-web(e)=e.type in ("webpage","post","post-weblog")
  let trad=all.filter(is-old)
  let web=all.filter(e=>not is-old(e) and is-web(e))
  let near=all.filter(e=>not is-old(e) and not is-web(e))
  let east=near.filter(e=>e.lang in ("zh","ja","ko")).sorted(key:e=>e.order)
  let west=near.filter(e=>e.lang not in ("zh","ja","ko")).sorted(key:e=>e.order)
  let sorted-es(es)=if order.len()==0{es}else{es.sorted(key:e=>{
    let i=order.position(x=>x==e.key or x==e.id)
    if i==none{(1,e.order)}else{(0,i)}
  })}
  let bib-title(c)=row(c,font:zh-kai,size:14pt,pos:center,above:14pt,below:12pt,sticky:true)
  let bib-group(items)=if items.len()>0{
    oni-bib-default(mode:"hanging",entries:sorted-es(items),hanging-indent:2em,leading:6pt,entry-spacing:6pt)
  }
  if all.len()>0 or has(manual){
    pagebreak(weak:true)
    row([引用書目],size:18pt,weight:"bold",pos:center,sticky:true)
    if has(manual){row(manual)}
    if slots.bib_entries.any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }else{
      if trad.len()>0{bib-title([一、傳統文獻]);bib-group(trad)}
      if near.len()>0{bib-title([#numbering("一、",if trad.len()>0{2}else{1})近人論著]);bib-group(east);bib-group(west)}
      if web.len()>0{bib-title([#numbering("一、",1 + if trad.len()>0{1}else{0} + if near.len()>0{1}else{0})電子資源]);bib-group(web)}
    }
  }
  if has(s("selected-bibliography")){
    row([Selected Bibliography],font:latin-serif,size:16pt,weight:"bold",pos:center,above:18pt,below:12pt,sticky:true)
    set text(font:latin-serif,size:12pt)
    set par(first-line-indent:0pt,hanging-indent:2em,leading:6pt,spacing:6pt)
    s("selected-bibliography")
  }
}
