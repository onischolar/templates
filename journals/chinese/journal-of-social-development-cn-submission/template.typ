#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],(),"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let row(c,font:zh-serif,size:12pt,bold:false,pos:left,above:0pt,below:6pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(4pt,18pt-size),spacing:calc.max(4pt,18pt-size),justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let title()=row(meta.title,font:zh-strong,size:16pt,bold:true,pos:center,above:12pt,below:12pt)
  if authors.len()>0 {
    title()
    let details=g("author_details").split("\n").map(l=>l.split("｜"))
    for (i,a) in authors.enumerate(){
      let d=details.find(r=>r.first(default:"")==a.name)
      let extra(j,k)=if d!=none and has(d.at(j,default:"")){d.at(j)}else{a.at(k,default:"")}
      let us=a.affiliation_list.map(x=>x.name).filter(has).dedup()
      row([作者#(i+1)：#a.name],bold:true,above:8pt)
      let fields=(
        ("单位",us.join("；")),("职称",extra(1,"position")),("学位",extra(2,"degree")),
        ("联系电话",extra(3,"phone")),("通讯地址",extra(4,"address")),
        ("E-mail",a.at("email",default:"")),("身份证号码",extra(5,"identity_number")),
      )
      grid(columns:(6em,1fr),column-gutter:1em,row-gutter:6pt,align:(left+top,left+top),
        ..fields.filter(x=>has(x.last())).map(x=>([#x.first()：],text(x.last()))).flatten())
    }
    if has(g("funding")) {row([基金项目：#g("funding")],above:12pt)}
    pagebreak(weak:true)
  }
  title()
  if has(s("abstract")) {row([#strong[提　要：]#s("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("　")],font:zh-kai)}
  if has(g("title_en")) {row(g("title_en"),font:latin-serif,bold:true,pos:center,above:8pt)}
  let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
  if en.len()>0 {row(en.join(", "),font:latin-serif,pos:center)}
  if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..xs)=>{
    let a=xs.pos();let n=a.last()
    if a.len()==1{numbering("一、",n)}
    else if a.len()==2{numbering("（一）",n)}
    else if a.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  })
  show heading:hd=>context {
    let mark=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(hd.location()))}
    block(width:100%,sticky:true,above:6pt,below:6pt,{
      set text(font:if hd.depth<=2{zh-strong}else{zh-serif},size:12pt,
        weight:if hd.depth<=2{"bold"}else{"regular"},top-edge:12pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(if hd.depth==1{center}else{left},[
        #if hd.depth>=3 {h(2em)}#mark#if mark!=[]{h(.4em)}#hd.body
      ])
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show quote.where(block:true):set text(font:zh-kai)
  if has(s("body")){s("body")}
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
  if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")){
    block(sticky:true,row([参考文献：],font:zh-strong,bold:true,above:6pt))
    let entries=slots.at("bib_entries",default:())
    let corrections=g("reference_text").split("\n").map(l=>l.split("｜")).filter(x=>x.len()==2 and has(x.last()))
    if entries.len()>0 {
      let revised=entries.map(e=>{
        let c=corrections.find(x=>x.first()==e.key)
        if c!=none{e.insert("body",text(c.last()))}
        e
      })
      render-bib(s("bib_manual"),size:10.5pt,leading:5pt)
      set text(size:10.5pt)
      oni-bib-default(mode:"hanging",entries:revised.filter(e=>e.lang=="zh")+revised.filter(e=>e.lang!="zh"),leading:5pt)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5pt)}
  }
}
