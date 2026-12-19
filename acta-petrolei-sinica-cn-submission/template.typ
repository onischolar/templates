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
  let affmap=meta.at("affiliations",default:()).map(a=>if repr(a).starts-with("\""){a}else{a.name})
  let units-of(s)={
    if s==""{()}
    else if s in affmap{(s,)}
    else{
      let lead=affmap.sorted(key:x=>0-x.len()).find(x=>s.starts-with(x+", "))
      if lead==none{split(s)}else{(lead,)+units-of(s.slice(lead.len()+2))}
    }
  }
  let units=authors.map(a=>units-of(a.at("affiliation",default:""))).flatten().dedup()
  let fallback-units=authors.map(a=>split(a.at("affiliation_en",default:""))).flatten().dedup()
  let english-unit(u)=authors.map(a=>{
    let i=units-of(a.at("affiliation",default:"")).position(v=>v==u)
    if i==none{""}else{split(a.at("affiliation_en",default:"")).at(i,default:"")}
  }).find(x=>x!="")
  let frame(c,s:10.5pt,lang:"zh")=block(breakable:true,{
    set text(font:serif,size:s,lang:lang)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    c
  })
  let group(en:false)={
    let key=if en{"name_en"}else{"name"}
    let listed=if en and units.len()==0{fallback-units}else{units}
    let enabled=authors.filter(a=>a.at(key,default:"")!="")
    if enabled.len()>0{
      align(center,frame(enabled.map(a=>{
        let connected=if en and units.len()==0{split(a.at("affiliation_en",default:""))}else{units-of(a.at("affiliation",default:""))}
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
  if slots.bib_entries.len()>0{heading(numbering:none)[参考文献];render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)}
  part("nomenclature",[符号说明])
  part("appendix",[附录])
}
