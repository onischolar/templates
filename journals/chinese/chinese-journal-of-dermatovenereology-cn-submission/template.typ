#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:), slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all.dedup(key:u=>u.name)
  let enunit(u)=all.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let idx=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
    [#if en {a.name_en}else{a.name}#if (units.len()>1 and idx.len()>0) or a.at("corresponding",default:false) {
      super([#if units.len()>1 and idx.len()>0 {idx.join(",")}#if a.at("corresponding",default:false) {"*"}])
    }]
  }).join(if en {[，]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or enunit(u)!=none).map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en{enunit(u).name_en}else{u.name}
  ]).join(if en {[; ]}else{[；]})
  let row(c,size:12pt,font:zh-serif,weight:"regular",above:0pt,below:6pt,style:"normal")=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt-size),spacing:calc.max(3pt,18pt-size),justify:true)
      c
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
  row(meta.title,font:zh-strong,weight:"bold")
  if authors.len()>0 {row(names())}
  let corr=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>[#a.name，#a.email])
  let notes=if named {(
    if units.len()>0 {[【作者单位】#addresses()]},
    if has(g("funding")) {[【基金项目】#g("funding")]},
    if has(g("author_bio")) {[【作者简介】#g("author_bio")]},
    if has(g("corresponding_author")) {[【通讯作者】#g("corresponding_author")]} else if corr.len()>0 {[【通讯作者】#corr.join([；])]},
  ).filter(has)}else{()}
  if notes.len()>0 {footnote(numbering:_=>"",notes.join(linebreak()));counter(footnote).update(0)}
  if has(s("abstract")) {row([#strong[【摘　要】]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[【关键词】]#meta.keywords_list.join("；")])}
  if has(g("classification")) or has(g("document_code")) {
    row([#if has(g("classification")) {[#strong[【中图分类号】]#g("classification")　]}
      #if has(g("document_code")) {[#strong[【文献标识码】]#g("document_code")]}])
  }
  if has(g("title_en")){row(g("title_en"),font:latin-serif,weight:"bold",above:6pt)}
  if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),font:latin-serif)}
  if units.any(u=>enunit(u)!=none){row([(#addresses(en:true))],font:latin-serif,style:"italic")}
  if named and has(g("corresponding_en")) {row([#strong[Corresponding author: ]#g("corresponding_en")],font:latin-serif)}
  if has(s("abstract-en")) {row([#strong[【Abstract】]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[【Key words】]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if has(g("trial_registration")) {row([临床试验注册：#g("trial_registration")])}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set figure(gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")) {s("body")}
  if has(s("appendix")) {context{
      let prior-head=counter(heading).get()
      let prior-fig=counter(figure.where(kind:image)).get()
      let prior-tab=counter(figure.where(kind:table)).get()
      let prior-eq=counter(math.equation).get()
      {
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
    }
      counter(heading).update(prior-head)
      counter(figure.where(kind:image)).update(prior-fig)
      counter(figure.where(kind:table)).update(prior-tab)
      counter(math.equation).update(prior-eq)
    }}
  if named and has(g("ethics")) {row([伦理审批：#g("ethics")])}
  if has(g("conflict")) {row([利益冲突：#g("conflict")])}
  if named and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    block(sticky:true,align(center,strong[【参考文献】]))
    let overrides=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if overrides.len()>0 and slots.bib_entries.len()>0 {
      let entries=slots.bib_entries.map(e=>{
        let o=overrides.find(x=>x.first()==e.key)
        if o!=none {e.insert("body",if e.label==none {[#text("["+str(e.index)+"] ")#text(o.last())]}else{text(o.last())})}
        e
      })
      render-bib(s("bib_manual"),size:12pt,leading:6pt)
      oni-bib-default(entries:entries,leading:6pt)
    }else{render-bib(s("bibliography"),size:12pt,leading:6pt)}
  }
  if named {
    for (k,label) in (("received_date","收稿日期"),("revised_date","修回日期"),("accepted_date","接收日期")) {
      if has(g(k)){align(right,[【#label】#g(k)])}
    }
  }
  if has(s("figures")) {s("figures")}
  if has(s("other")) {s("other")}
}
