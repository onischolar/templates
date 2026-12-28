#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=zh-kai
  let frame(c,s:10.5pt,font:serif)=block(breakable:true,{
    set text(font:font,size:s)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
    c
  })
  let folks(en:false)={
    let key=if en{"name_en"}else{"name"}
    let unit=if en{"name_en"}else{"name"}
    let rows=authors.filter(a=>a.at(key,default:"")!="")
    if rows.len()>0{
      align(center,frame(rows.map(a=>a.at(key)).join(if en{", "}else{"，"}),s:12pt,font:if en{serif}else{kai}))
      for u in rows.map(a=>a.at("affiliation_list",default:()).map(u=>u.at(unit,default:""))).flatten().filter(v=>v!="").dedup(){
        align(center,frame(u,s:9.5pt))
      }
    }
  }
  let bar=context{
    let page-current=counter(page).get().first()
    if page-current>1 and get("short_title")!=""{
      align(center,text(font:serif,size:9pt,get("short_title")))
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:29mm,top:28mm,bottom:27mm),header:bar,numbering:"1",number-align:bottom+center)
  set text(font:serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:22pt,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading.where(level:1):set align(center)
  show heading:it=>block(sticky:true,above:if it.level==1{13pt}else{8pt},below:5pt,{
    set text(font:sans,size:if it.level==1{13pt}else if it.level==2{11.5pt}else{10.5pt},weight:"bold")
    if it.numbering!=none { context [#counter(heading).display(it.numbering)#h(1em)] }
    it.body
  })
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"corollary"),figure.where(kind:"proposition"),figure.where(kind:"conjecture"),figure.where(kind:"definition"),figure.where(kind:"remark"),figure.where(kind:"example"),figure.where(kind:"proof")): it=>{
    show strong: set text(font:sans)
    it
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set table(inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  show regex("[!-~]{52,}"): x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  align(center,block(sticky:true,below:10pt,frame(strong(meta.title),s:18pt,font:sans)))
  folks()
  if not blind{
    let emails=authors.map(a=>a.at("email",default:"")).filter(v=>v!="").dedup()
    if get("corresponding_email")!=""{emails=(get("corresponding_email"),)}
    if emails.len()>0 {
      align(center,frame([E-mail: #emails.map(m=>link("mailto:"+m,m)).join("; ")],s:9pt))
    }
  }
  if "abstract" in slots{v(8pt);frame([#strong[摘要：]#slots.abstract])}
  if meta.keywords_list.len()>0{frame([#strong[关键词：]#meta.keywords_list.join("；")])}
  if get("msc")!=""{frame([#strong[MR（2020）分类号：]#get("msc")],s:9.5pt)}
  slots.body
  let part(k,t)=if k in slots{heading(numbering:none,t);slots.at(k)}
  if not blind{
    part("funding",[基金项目]);part("acknowledgements",[致谢]);part("author-contributions",[作者贡献])
  }
  if slots.bibliography not in (none,[],[ ]){heading(numbering:none)[参考文献];render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)}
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

  if slots.at("appendix",default:[]) not in (none,[],[ ]){render-appendix(slots.appendix)}
  if get("title_en")!="" or "abstract-en" in slots{
    v(10pt)
    if get("title_en")!=""{align(center,frame(strong(get("title_en")),s:14pt))}
    folks(en:true)
    if "abstract-en" in slots{frame([#strong[Abstract: ]#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0{frame([#strong[Keywords: ]#meta.keywords_en_list.join("; ")])}
    if get("msc")!=""{frame([#strong[Mathematics Subject Classification: ]#get("msc")],s:9.5pt)}
  }
  if not blind{slots.at("author-notes",default:[])}
}
