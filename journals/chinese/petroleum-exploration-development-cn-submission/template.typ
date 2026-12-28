#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let units-of(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let units=authors.map(units-of).flatten().dedup()
  let registry=authors.map(a=>a.affiliation_list).flatten()
  let english-unit(u)={let x=registry.find(q=>q.name==u and q.at("name_en",default:"")!="");if x==none{""}else{x.name_en}}
  let frame(c,s:10.5pt,lang:"zh")=block(breakable:true,{
    set text(font:serif,size:s,lang:lang)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=units
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=units-of(a)
        let marks=connected.dedup().map(u=>str(listed.position(v=>v==u)+1)).join(",")
        [#a.at(key)#if listed.len()>1 and marks!=""{super(marks)}]
      }).join(if en{", "}else{"，"}),s:11.5pt,lang:if en{"en"}else{"zh"}))
      for (i,u) in listed.enumerate(){
        let line=if en{english-unit(u)}else{u}
        if line!=none and line!=""{
          align(center,frame([#if listed.len()>1{[#(i+1). ]}#line],s:10pt,lang:if en{"en"}else{"zh"}))
        }
      }
    }
  }
  let label(t,c,lang:"zh")=frame([#strong(t)#c],lang:lang)
  let part(k,t)=if has(k){heading(numbering:none,t);slots.at(k)}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5pt,spacing:5pt,justify:true)
  set heading(numbering:"1.1")
  show heading: it=>block(sticky:true,above:if it.level==1{11pt}else{7pt},below:5pt,{
    set text(font:sans,size:if it.level==1{13pt}else if it.level==2{11.5pt}else{10.5pt},weight:"bold")
    if it.numbering!=none{context [#counter(heading).display(it.numbering)#h(.8em)]}
    it.body
  })
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.7em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show regex("[!-~]{56,}"): x=>x.text.clusters().chunks(10).map(t=>t.join("")).join(sym.zws)
  align(center,block(sticky:true,below:8pt,text(font:sans,size:18pt,weight:"bold",meta.title)))
  group()
  if not blind and has("funding"){label([基金项目：],slots.funding)}
  if has("abstract"){label([摘要：],slots.abstract)}
  if meta.keywords_list.len()>0{label([关键词：],meta.keywords_list.join("；"))}
  if g("title_en")!="" or has("abstract-en"){
    v(7pt)
    if g("title_en")!=""{align(center,frame(strong(g("title_en")),s:13.5pt,lang:"en"))}
    group(en:true)
    if has("abstract-en"){label([Abstract: ],slots.at("abstract-en"),lang:"en")}
    if meta.keywords_en_list.len()>0{label([Keywords: ],meta.keywords_en_list.join("; "),lang:"en")}
  }
  slots.body
  if not blind{part("acknowledgements",[致谢]);part("author-contributions",[作者贡献])}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){heading(numbering:none)[参考文献];render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)}
  part("nomenclature",[符号说明])
  if has("appendix"){
      let ap-content=slots.at("appendix",default:none)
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
    }
  if not blind {part("author-bios",[作者简介])}
}
