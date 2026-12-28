#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten()
  let orgs=units.map(u=>u.name).filter(has).dedup()
  let enunit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let ns=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup()
    if has(n){[#n#if ns.len()>0 or a.at("corresponding",default:false){super([#ns.join(",")#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=orgs.enumerate().filter(((i,n))=>not en or enunit(n)!=none).map(((i,n))=>[
    #[#(i+1). ]#if en{enunit(n).name_en}else{n}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let front(c,size:12pt,font:zh-serif,weight:"regular",style:"normal",where:left,sticky:false,above:5pt,below:5pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:where==left)
      align(where,c)
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let dates=(
    if has(m("received_date")){[收稿日期：#m("received_date")]},
    if has(m("revised_date")){[修回日期：#m("revised_date")]},
    if has(m("accepted_date")){[接受日期：#m("accepted_date")]},
  ).filter(has)
  let notices=if named{(
    if dates.len()>0{dates.join(h(.8em))},
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("funding_en")){[Funding: #m("funding_en")]},
    if has(m("equal_contribution")){[共同第一作者：#m("equal_contribution")]},
    if has(m("corresponding_bio")){[通信作者：#m("corresponding_bio")]},
  ).filter(has)}else{()}
  front([#meta.title#if notices.len()>0{footnote(numbering:_=>[],notices.join(linebreak()))}],size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,above:9pt,below:9pt)
  if people.len()>0{front(byline(),size:12pt,where:center,sticky:true)}
  if notices.len()>0{counter(footnote).update(0)}
  if orgs.len()>0{front([（#addresses()）],where:center,sticky:true)}
  if has(s("abstract")){front([#text(font:zh-strong)[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),size:16pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:8pt)}
    if has(byline(en:true)){front(byline(en:true),font:latin-serif,where:center,sticky:true)}
    if orgs.any(n=>enunit(n)!=none){front([（#addresses(en:true)）],font:latin-serif,style:"italic",where:center)}
    if has(s("abstract-en")){front([#strong[Abstract：]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Key words：]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body = s("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言], [绪论])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.len()==1 and n.first()==1{return []}
      n.at(0) -= 1
    }
    if n.len()>3{numbering("①",n.last())}else{numbering("1.1.1", ..n)}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:8.7pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[绪论]){[]}else{it}
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(body){body}
  if has(s("appendix")){{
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
  if named and has(s("acknowledgements")){heading(numbering:none)[志谢];s("acknowledgements")}
  if has(m("aigc")){front([#strong[生成式人工智能使用说明　]#m("aigc")],size:12pt)}
  if named {
    for (k,label) in (("conflict",[利益冲突]),("ethics",[伦理声明]),("contributions",[作者贡献声明])) {
      if has(m(k)){front([#strong(label)　#m(k)],size:12pt)}
    }
  }
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([参考文献],font:zh-strong,size:11pt,weight:"bold",sticky:true,above:8pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
