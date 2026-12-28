#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // A continuation label is rendered by the engine before the repeated column headings.
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0 {none}else{
    block(width:100%,inset:(bottom:5pt),align(center,[
      续表 #counter(figure.where(kind:table)).display() \
      #text(font:latin-serif)[Continued Tab. #counter(figure.where(kind:table)).display()]
    ]))
  })
  let has(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  let row(c,fs:10.5pt,face:zh-serif,w:"regular",al:left,after:5pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.4,spacing:fs*.4,justify:al==left)
    align(al,c)
  })
  let author(a,en:false)={
    let tr=a.at("name_en",default:"")
    let parts=if has(tr) {tr.split(" ").filter(x=>x!="")}else{()}
    if en and parts.len()>1 and a.name.contains(regex("\\p{Han}")) {
      upper(parts.first())+" "+parts.slice(1).join("")
    } else if en and has(tr) {tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0 {super(ids.map(n=>str(units.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false) {super("*")}
  }
  let unit-list(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let tr=affiliations.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let u=if en {if tr!=none {tr.name_en}}else{n}
      if has(u) {out.push(if units.len()>1 {[#(i+1). #u]}else{u})}
    }
    out.join(if en {"; "}else{"；"})
  }
  let note-items=if meta.is_blind {()}else{(
    ("received_date","收稿日期："),
    ("revised_date","修回日期："),
    ("funding","基金项目："),
    ("author_bio","第一作者："),
    ("corresponding_info","通信作者："),
    ("contact_address","联系信息："),
  ).filter(x=>has(field(x.first())))}
  let foot-info()=block(width:100%,{
    line(length:33%,stroke:.45pt)
    v(3pt)
    for (k,label) in note-items {row([#strong[#label]#field(k)],fs:9pt,after:3pt)}
  })
  context {
    if note-items.len()>0 and measure(foot-info(),width:160mm).height < 42mm {
      place(bottom,float:true,clearance:6pt,foot-info())
    }
  }
  row(meta.title,fs:22pt,face:zh-serif,al:center,after:12pt,sticky:true)
  if has(field("subtitle")) {row([——#field("subtitle")],fs:14pt,face:zh-serif,al:center,after:7pt,sticky:true)}
  if authors.len()>0 {
    row(authors.map(a=>author(a)).join("，"),fs:12pt,face:zh-kai,al:center,after:7pt,sticky:true)
    if units.len()>0 {row([（#unit-list()）],fs:10.5pt,al:center,after:8pt,sticky:has(slot("abstract")))}
  }
  if has(slot("abstract")) {row([#strong[摘　要：]#slot("abstract")],sticky:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(field("clc")) or has(field("document_code")) or has(field("article_number")) {
    row({
      for (k,l) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")) {
        if has(field(k)) { [#strong[#l]#field(k)] ; h(1.5em)}
      }
    },fs:9pt,after:5pt)
  }
  if has(field("doi")) {row([DOI：#field("doi")],fs:9pt)}
  if has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(field("title_en")) {row(field("title_en"),fs:14pt,face:latin-serif,w:"bold",al:center,after:8pt,sticky:true)}
    if authors.len()>0 {
      row(authors.map(a=>author(a,en:true)).join(", "),fs:11pt,face:latin-serif,al:center,sticky:true)
      let tr=unit-list(en:true)
      if has(tr) {row([(#tr)],face:latin-serif,al:center,sticky:has(slot("abstract-en")))}
    }
    if has(slot("abstract-en")) {row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,after:8pt)}
  }
  context {
    if note-items.len()>0 and measure(foot-info(),width:160mm).height >= 42mm {
      foot-info()
    }
  }

  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:15pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading:it=>context {
    if it.numbering!=none { [#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)#it.body] } else {it.body}
  }
  // The official submission guide suppresses both numbering and visible title for the introduction.
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[]
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)}else{it}
  }

  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  if has(slot("body")) {slot("body")}
  if has(slot("appendix")) {{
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
  if not meta.is_blind and has(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    row(slot("acknowledgements"),fs:9pt)
  }
  if has(slot("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(slot("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
