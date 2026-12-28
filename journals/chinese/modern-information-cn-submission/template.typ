#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{[表#counter(figure.where(kind:table)).display()（续）]})
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    let note=if parts.note!=none{block(width:100%,above:2pt,align(left,text(size:6.5pt,[#if parts.kind==table{[注：]}#parts.note])))}
    if parts.above{captions;parts.body;note}else{parts.body;note;captions}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{h(1em)})
  let addresses(en:false)={
    let known=units.filter(u=>not en or eng(u)!=none)
    let rows=known.map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{[（#rows.join("；")）]}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:center,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:size*.5,below:size*.5,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:a==left)
      align(a,c)
    })
  }
  row(meta.title,size:14pt,sticky:true)
  row(names(),sticky:true)
  row(addresses(),size:9pt,sticky:true)
  if has(s("abstract")){row([摘  要：#s("abstract")],size:9pt,font:zh-kai,a:left)}
  if meta.keywords_list.len()>0{row([关键词：#meta.keywords_list.join("; ")],size:9pt,font:zh-kai,a:left)}
  if has(p("clc")){row([分类号：#p("clc")],size:9pt,font:zh-kai,a:left)}
  row(p("title_en"),font:latin-serif,size:12pt,sticky:true)
  row(names(en:true),font:latin-serif,sticky:true)
  row(addresses(en:true),font:latin-serif,size:9pt,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:9pt,a:left)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,a:left)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if not meta.is_blind and (has(p("received")) or has(p("funding")) or has(p("author_bio")) or has(p("correspondence")) or emails.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(p("received")){[收稿日期：#p("received")];parbreak()}
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
      if has(p("correspondence")) or emails.len()>0{[通信作者：#p("correspondence")#if emails.len()>0{h(.5em);emails.join("；")}]}
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):set text(font:latin-serif.slice(0,3)+zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,size:10.5pt)
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading:it=>{
    let intro=it.level==1 and counter(heading).get().first()==1 and it.body in ([引言],[Introduction])
    if intro{counter(heading).update(0)}
    else{block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}#it.body])}
  }
  set figure(numbering:"1",gap:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.caption:set text(font:latin-serif.slice(0,3)+zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure.caption(separator:h(.8em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show table:it=>align(center,block(breakable:true,stroke:(bottom:0.5pt),it))
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],a:left)}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参#h(.3em)考#h(.3em)文#h(.3em)献],font:zh-strong,size:9pt,bold:true)
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1em)}
  }
  if not meta.is_blind and has(p("author_contribution")){row([作者贡献声明：#p("author_contribution")],a:left,size:9pt)}
  if has(p("supporting_data")){row([支撑数据：#p("supporting_data")],a:left,size:9pt)}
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
}
