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
  let split(s)=s.split(regex("\s*[；;]\s*")).filter(v=>v!="")
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>{let k=u.at("name",default:"");if k in ("",none){u.at("name_en",default:"")}else{k}}).filter(v=>v not in ("",none)).dedup()
  let units=authors.map(units-of).flatten().dedup()
  let english-unit(u)={let n=raw.find(x=> (x.at("name",default:"")==u or (x.at("name",default:"") in ("",none) and x.at("name_en",default:"")==u)) and x.at("name_en",default:"") not in ("",none));if n!=none{n.name_en}else{""}}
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
        let line=if en and units.len()>0{english-unit(u)}else{u}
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
  let first-note=(not blind and (has("funding") or has("author-bios"))) or (blind and g("funding_category")!="")
  align(center,block(sticky:true,below:8pt,text(font:sans,size:18pt,weight:"bold",[
    #meta.title#if first-note{footnote(numbering:_=>[],{
      if not blind{
        if has("funding"){label([基金项目：],slots.funding)}
        if has("author-bios"){frame(slots.at("author-bios"),s:9pt)}
      }else{label([基金项目：],g("funding_category"))}
    })}
  ])))
  if first-note{counter(footnote).update(0)}
  group()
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
  if slots.bibliography not in (none,[]){heading(numbering:none)[参考文献];render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)}
  part("nomenclature",[符号说明])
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
}
