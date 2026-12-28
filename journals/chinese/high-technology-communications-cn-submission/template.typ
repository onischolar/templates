#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let value(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let people=if meta.is_blind {()}else{meta.authors}
  let affiliations=people.map(p=>p.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(x=>x.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(p=>p.name))
  // Authors submit A4 single-sided; final journal pages use a different trim and two columns.
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:12pt,face:zh-serif,w:"regular",al:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:al==left)
    align(al,c)
  })
  let name(p,en:false)={
    let translated=p.at("name_en",default:"")
    if en and has(translated) {translated}else{p.name}
    let indices=p.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup()
    if units.len()>1 and indices.len()>0 {super(indices.map(x=>str(units.position(y=>y==x)+1)).join(","))}
    if p.at("corresponding",default:false) {super("*")}
  }
  let unit-line(en:false)={
    let pieces=()
    for (i,n) in units.enumerate(){
      let tr=affiliations.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let u=if en {if tr!=none {tr.name_en}}else{n}
      if has(u) {pieces.push(if units.len()>1 {[#(i+1). #u]}else{u})}
    }
    pieces.join(if en {"; "}else{"；"})
  }
  row(meta.title,fs:18pt,face:zh-strong,w:"bold",al:center,after:12pt,sticky:true)
  if people.len()>0 {
    row(people.map(p=>name(p)).join("　"),fs:12pt,al:center,after:7pt,sticky:true)
    if units.len()>0 {row([（#unit-line()）],fs:10.5pt,al:center,after:8pt,sticky:has(section("abstract")))}
  }
  if has(section("abstract")) {
    row([#strong[摘　要　]#section("abstract")],fs:10.5pt,after:5pt,sticky:meta.keywords_list.len()>0)
  }
  if meta.keywords_list.len()>0 {row([#strong[关键词　]#meta.keywords_list.join("；")],fs:10.5pt,after:8pt)}
  if has(value("title_en")) or has(section("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(value("title_en")) {row(value("title_en"),fs:14pt,face:latin-serif,w:"bold",al:center,after:9pt,sticky:true)}
    if people.len()>0 {
      row(people.map(p=>name(p,en:true)).join(", "),fs:11pt,face:latin-serif,al:center,sticky:true)
      let org=unit-line(en:true)
      if has(org) {row([(#org)],fs:10.5pt,face:latin-serif,al:center,sticky:has(section("abstract-en")))}
    }
    if has(section("abstract-en")) {
      row([#strong[Abstract　]#section("abstract-en")],fs:10.5pt,face:latin-serif,after:5pt,sticky:meta.keywords_en_list.len()>0)
    }
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif,after:9pt)}
  }

  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)}else{it}
  }
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:6pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,weight:"regular",p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  if has(section("body")) {section("body")}
  if has(section("appendix")) {{
      let ap-content=section("appendix")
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
  if not meta.is_blind and has(section("acknowledgements")) {heading(numbering:none)[致谢];section("acknowledgements")}
  if has(section("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(section("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }

  // Actual supplied submission supplement only. The signed declaration is provided by the author.
  let supplemental=(
    ("funding","基金项目："),
    ("research_area","学科领域："),
    ("research_background","研究意义与创新："),
    ("author_statement","作者声明："),
    ("author_bio","第一作者资料："),
    ("corresponding_info","通信作者资料："),
    ("contact_address","联系信息："),
  ).filter(x=>has(value(x.first())))
  if not meta.is_blind and supplemental.len()>0 {
    pagebreak(weak:true)
    row([投稿附页],fs:16pt,face:zh-strong,w:"bold",al:center,after:12pt,sticky:true)
    row([#strong[论文题名：]#meta.title],fs:12pt)
    for (k,label) in supplemental {row([#strong[#label]#value(k)],fs:12pt,after:8pt)}
  }
}
