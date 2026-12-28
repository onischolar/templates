#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let review=g("kind")=="review"
  let authors=if named {meta.authors}else{()}
  let allunits=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=allunits.dedup(key:u=>u.name)
  let enunit(u)=allunits.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if (units.len()>1 and ids.len()>0) or a.at("corresponding",default:false) or (not review and a.at("equal_contribution",default:false)) {
      super([#if units.len()>1 and ids.len()>0 {ids.join(",")}#if a.at("corresponding",default:false) {"*"}#if not review and a.at("equal_contribution",default:false) {"#"}])
    }]
  }).join(h(1em))
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 { [#(i+1). ] }#if en {enunit(u).name_en}else{u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c,size:10.5pt,font:zh-serif,pos:left,above:0pt,below:14.5pt,bold:false,inset:0pt)=block(
    width:100%,above:above,below:below,inset:(x:inset),{
      set par(first-line-indent:0pt,leading:calc.max(3pt,25pt - size),justify:pos==left)
      align(pos,text(c,font:font,size:size,weight:if bold {"bold"}else{"regular"},top-edge:size,bottom-edge:0pt))
    }
  )
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom,footer-descent:19pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:14.5pt,spacing:14.5pt,justify:true)
  set par.line(numbering:"1",number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
  show strong:it=>it.body
  let notes=if named {
    let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，#a.email])
    let eq=if review {()}else{authors.filter(a=>a.at("equal_contribution",default:false)).map(a=>a.name)}
    (
      if has(g("received_date")) {[收稿日期：#g("received_date")]},
      if has(g("funding")) {[基金项目：#g("funding")]},
      if has(g("author_bio")) {[作者简介：#g("author_bio")]},
      if has(g("corresponding_details")) {[\*通讯作者：#g("corresponding_details")]}
      else if corr.len()>0 {[\*通讯作者：#corr.join([；])]},
      if eq.len()>0 {[\#同等贡献作者：#eq.join("、")]},
    ).filter(has)
  }else{()}
  if review and named and has(g("research_experience")) {
    row([研究经历和写作背景介绍],pos:center,below:14.5pt)
    row(g("research_experience"),below:14.5pt)
  }
  row(meta.title,size:10.5pt,pos:center,above:5pt,below:14.5pt)
  if authors.len()>0 {row(names(),pos:center,below:14.5pt)}
  if units.len()>0 {row([（#addresses()）],pos:center,below:14.5pt)}
  if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  if has(s("abstract")) {row([摘 要：#s("abstract")])}
  if meta.keywords_list.len()>0 {row([关键词：#meta.keywords_list.join("；")])}
  let code=g("document_code")
  if has(g("classification")) or has(code) or has(g("article_number")) {
    row([#if has(g("classification")) {[中图分类号：#g("classification")　]}
      #if has(code) {[文献标识码：#code　]}
      #if has(g("article_number")) {[文章编号：#g("article_number")]}])
  }
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,sticky:true,above:14.5pt,below:14.5pt,{
    set par(first-line-indent:0pt,leading:14.5pt,spacing:14.5pt,justify:true)
    let mark=if it.numbering!=none {context [#counter(heading).display(it.numbering)#h(.6em)]}else{[]}
    text(font:zh-serif,size:10.5pt,weight:"regular",[#mark#it.body])
  })
  show figure:set block(above:6pt,below:6pt)
  set figure(gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:16pt,spacing:16pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:16pt,spacing:16pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")) {
    show heading.where(level:1):h=>context {
      let first=query(heading.where(level:1)).first(default:none)
      if h.body in ([引言],[前言]) and first!=none and h.location()==first.location() {counter(heading).update(0)}else{h}
    }
    slots.body
  }
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    heading(numbering:none)[参考文献：]
    let tr=g("reference_translation").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if (tr.len()>0 or overrides.len()>0) and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        let v=tr.find(x=>x.first()==e.key)
        if o!=none {e.insert("body",if e.label==none {[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        if e.lang=="zh" and v!=none {e.insert("body",[#e.body#linebreak()#text(v.last(),font:latin-serif)])}
        e
      })
      set text(size:10.5pt)
      render-bib(s("bib_manual"),size:10.5pt,leading:14.5pt)
      oni-bib-default(entries:entries,leading:14.5pt)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:14.5pt)}
  }
  if has(g("title_en")) {row(g("title_en"),font:latin-serif,pos:center,above:14.5pt,below:14.5pt)}
  if authors.any(a=>has(a.at("name_en",default:""))) {row(names(en:true),font:latin-serif,pos:center,below:14.5pt)}
  if units.any(u=>enunit(u)!=none) {row([(#emph(addresses(en:true)))],font:latin-serif,pos:center,below:14.5pt)}
  if has(s("abstract-en")) {row([Abstract: #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([Key words: #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if named and has(g("corresponding_en")) {
    row([#if authors.any(a=>a.at("corresponding",default:false)) [\*Corresponding author, ] else [Author, ]#g("corresponding_en")],font:latin-serif)
  }
  if has(s("appendix")) {{
      let ap-content=s("appendix")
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
  if has(s("other")) {s("other")}
}
