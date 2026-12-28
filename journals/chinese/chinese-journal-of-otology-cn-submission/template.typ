#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],())
  let units=records.map(x=>x.name).filter(has).dedup()
  let sz=10.5pt
  let pitch=16pt
  let lead=pitch - sz
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,size:sz,p:pitch,font:zh-serif,weight:"regular",pos:left,
      above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,p - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let name=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(i=>i!=none).dedup()
    if en{name}else{[#name#if units.len()>1 and ids.len()>0{super(ids.map(i=>str(i+1)).join(","))}]}
  }).join(if en{[, ]}else{[，]})
  let address=units.enumerate().map(((i,n))=>[
    #if units.len()>1{super(str(i+1))}#n
  ]).join([；])
  let first-en=if authors.len()>0{
    authors.first().affiliation_list.map(u=>u.at("name_en",default:"")).filter(has).dedup().join("; ")
  }else{""}
  let first-cn=if authors.len()>0{authors.first().affiliation_list.map(u=>u.name).filter(has).dedup().join("；")}else{""}
  let contact=if has(g("corresponding_author")){g("corresponding_author")}else{
    authors.filter(a=>a.at("corresponding",default:false) or a.at("is_corresponding",default:false))
      .map(a=>if has(a.at("email",default:"")){a.name+"，"+a.email}else{a.name}).join("；")
  }
  let notes=if named{(
    if has(first-cn){[作者单位：#first-cn]}else{[]},
    if has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if has(g("author_bio")){[第一作者简介：#g("author_bio")]}else{[]},
    if has(contact){[通信作者：#contact]}else{[]},
  ).filter(has)}else{()}
  set footnote(numbering:"1")
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],
    size:18pt,p:24pt,font:zh-strong,weight:"bold",pos:center,below:7pt,sticky:true)
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{
    row(names(),size:12pt,p:18pt,pos:center,below:4pt)
    if has(address){row(address,pos:center,below:5pt)}
  }
  if has(s("abstract")){row([#strong[〖摘要〗] #s("abstract")],above:pitch/2)}
  if meta.keywords_list.len()>0{row([#strong[〖关键词〗] #meta.keywords_list.join("；")])}
  if has(g("classification")){row([中图分类号：#g("classification")])}
  if has(g("title_en")){row(g("title_en"),font:latin-serif,size:14pt,p:21pt,pos:center,weight:"bold",above:9pt,below:6pt,sticky:true)}
  if authors.len()>0 and has(names(en:true)){row(names(en:true),font:latin-serif,size:11pt,p:17pt,pos:center,below:4pt)}
  if has(first-en){row(first-en,font:latin-serif,size:10.5pt,pos:center,below:6pt)}
  if has(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],font:latin-serif,above:5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words] #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:sz)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if named and has(g("ethics")){row([伦理审批：#g("ethics")],above:5pt)}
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
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:5pt)}
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    let entries=slots.at("bib_entries",default:())
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()>=2 and has(x.at(1)))
    if corrections.len()>0 and entries.len()>0{
      let revised=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        if c!=none{
          let value=c.slice(1).map(x=>text(x)).join(linebreak())
          e.insert("body",if e.label==none{[#text("["+str(e.index)+"] ")#value]}else{value})
        }
        e
      })
      render-bib(s("bib_manual"),size:10.5pt,leading:5.5pt)
      set text(size:10.5pt)
      oni-bib-default(mode:"hanging",entries:revised,leading:5.5pt)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,hanging-indent:24pt)}
  }
}
