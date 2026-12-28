#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let authors=if blind {()} else {meta.authors}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let cn=zh-serif+latin-serif
  let pitch=12.6pt
  let lead=pitch - 10.5pt
  let width=159.2mm
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"")!="").map(a=>{
    let name=if en {a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>str(units.position(n=>n==u.name)+1)).dedup()
    [#name#if units.len()>1 and ix.len()>0 {super(ix.join(",")+ "）")}]
  }).join(if en{[, ]}else{[　]})
  let unit-line(en:false)=units.enumerate().map(((i,u))=>{
    let ue=records.find(x=>x.name==u and x.at("name_en",default:"")!="")
    let name=if en {if ue==none{""}else{ue.name_en}}else{u}
    if name!=""{[#if units.len()>1 {[#(i+1)）]}#name]}
  }).filter(x=>x!=none).join(linebreak())
  let row(content,where:left,size:10.5pt,weight:"regular",font:cn)=if content not in (none,[],""){
    block(width:100%,above:lead,below:lead,{
      set text(font:font,size:size,weight:weight)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
      align(where,content)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",header:none,footer-descent:12mm)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let notes=if blind {()}else{
    let emails=authors.map(a=>a.at("email",default:"")).filter(x=>x!="").dedup()
    let vals=(if g("funding")!=""{[基金项目：#g("funding")]},if g("author_bio")!=""{[作者简介：#g("author_bio")]},
      if emails.len()>0{[E-mail：#emails.join("；")]})
    vals.filter(x=>x!=none)
  }
  row([#meta.title#if notes.len()>0{footnote(numbering:_=>"*",notes.join(linebreak()))}],where:center,size:14pt,weight:"bold")
  if notes.len()>0{counter(footnote).update(0)}
  if authors.len()>0{row(names(),where:center); row(unit-line(),where:center)}
  if has("abstract"){row([#strong[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if g("doi")!=""{row([DOI：#g("doi")])}
  v(pitch)
  set heading(numbering:"1.1")
  show heading:set text(font:cn,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  set figure(numbering:"1",gap:lead)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:pitch,below:pitch)
  show figure.caption:c=>block(width:100%,above:lead,below:lead,inset:(bottom:if c.kind==table{5pt}else{0pt}),sticky:c.kind==table,
    align(center,{set par(first-line-indent:0pt,leading:lead,spacing:lead);c}))
  show figure.where(kind:image):f=>context{
    let no=if f.caption!=none{numbering(f.numbering,..f.caption.counter.at(f.location()))}else{""}
    show block:b=>{
      let first=if b.body != auto and b.body != none{b.body.fields().at("children",default:(b.body,)).at(0,default:[])}else{[]}
      let label=if first != auto and first != none{first.fields().at("text",default:"")}else{""}
      let panel=label.starts-with("(") and label.contains(")")
      if b.above==.35em and b.body != auto and b.body != none and b.body.func()!=align and not panel{
        block(width:100%,above:.35em,align(center,[Figure #no　#b.body]))
      }else{b}
    }
    f
  }
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
    show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
    let kids=f.body.at("children",default:())
    let t=if kids.len()>0 and kids.first().func()==table{kids.first()}else{none}
    if t!=none and f.caption!=none{
      let same=t.columns.all(x=>x==auto)
      let w=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let label=block(width:w,above:0pt,below:0pt,align(center,[表#no（续）]))
        let extra=if continued{measure(label,width:w).height+6pt}else{0pt}
        block(width:if same{w*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:w,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let tail=kids.slice(1).join()
      let translation={
        show block:b=>if b.body.func()!=align{align(center,[Table #no　#b.body])}
        tail
      }
      let notes={
        show block:b=>if b.body.func()==align{b}
        tail
      }
      block(width:100%,above:pitch,below:pitch,breakable:measure(t,width:width).height>pitch*10,{
        block(width:100%,above:0pt,below:lead,sticky:true,{f.caption;translation})
        t
        notes
      })
    }else{block(above:pitch,below:pitch,breakable:true,f)}
  }
  s("body")
  if has("appendix"){{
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
  if not blind and has("acknowledgements"){row([#strong[致谢：]#s("acknowledgements")])}
  if not blind and g("contributions")!=""{row([#strong[作者贡献声明：]#g("contributions")])}
  if has("bibliography"){
    heading(numbering:none)[参考文献/References]
    render-bib(s("bibliography"),size:10.5pt,leading:lead,hanging-indent:21pt)
  }
  if g("title_en")!="" or has("abstract-en") or meta.keywords_en_list.len()>0{
    v(pitch)
    row(g("title_en"),where:center,size:14pt,weight:"bold",font:latin-serif)
    if authors.len()>0{row(names(en:true),where:center,font:latin-serif);row(unit-line(en:true),where:center,font:latin-serif)}
    if has("abstract-en"){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif+zh-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
