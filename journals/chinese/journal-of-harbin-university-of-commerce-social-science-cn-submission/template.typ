#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  let byline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[(#(i+1)) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:4pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:14pt,base:20pt,bold:true,sticky:true,space:4pt)
      row(emph(byline(en:true)),font:latin-serif,size:11pt,base:16pt)
      row(unitline(en:true),font:latin-serif,size:10pt,base:15pt)

    }else{
      row(meta.title,font:zh-strong,size:16pt,base:22pt,bold:true,sticky:true,space:4pt)
      row(byline(),size:11pt,base:16pt)
      row(unitline(),size:10pt,base:15pt)

    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    if has(content){row([#strong(if en{[Abstract: ]}else{[摘要：]})#content],font:if en{latin-serif}else{zh-serif},size:11pt,base:17pt,space:2pt)}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:11pt,base:17pt,space:2pt)}
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set footnote(numbering:"①")
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一、",n)}
    else if ns.len()==2{numbering("（一）",n)}
    else if ns.len()==3{numbering("1．",n)}
    else{numbering("(1)",n)}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:2pt)
  set math.equation(numbering:"(1)",supplement:[式])
  let appendices(doc)={
    counter(heading).update(0)
    set heading(supplement:[附录],numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1{[附录 #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    let nodes=doc.fields().at("children",default:(doc,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).fields().at("depth",default:1)==1)
    let part(c,letter)={
      for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
      counter(math.equation).update(0)
      let n(i)=letter+str(i)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n)
      set math.equation(numbering:i=>"("+n(i)+")")
      c
    }
    if cuts.len()==0{heading(numbering:none)[附录 A];counter(heading).update(1);part(doc,"A")}
    else{for (i,start) in cuts.enumerate(){
      let stop=cuts.at(i+1,default:nodes.len())
      nodes.at(start)
      let pre=if i==0{nodes.slice(0,start)}else{()}
      part((pre+nodes.slice(start+1,stop)).join(),numbering("A",i+1))
    }}
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let entries=slots.bib_entries
    let western=("en","de","fr","es","pt","it","nl","pl","cs","sk","sv","no","da","fi","ro","tr","hu","el","bg","hr","sr","sl")
    let ordered=(entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)
      + entries.filter(e=>e.lang=="ja").sorted(key:e=>e.order)
      + entries.filter(e=>e.lang in western).sorted(key:e=>e.order)
      + entries.filter(e=>e.lang=="ru").sorted(key:e=>e.order)
      + entries.filter(e=>e.lang not in ("zh","ja","ru")+western).sorted(key:e=>e.order))
    render-bib(s("bib_manual"),size:11pt,leading:6pt,hanging-indent:2em)
    render-bib(oni-bib-default(mode:"hanging",entries:ordered),size:11pt,leading:6pt,hanging-indent:2em)
  }
  titles()
  abs()
  titles(en:true)
  abs(en:true)
  let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
  if has(fund){row([#strong[基金项目：]#fund],size:10pt,space:2pt)}
  if not meta.is_blind{
    if has(m("author_details")){row([#strong[作者简介：]#m("author_details")],size:10pt,space:2pt)}
    if has(m("contact")){row([#strong[作者联系方式：]#m("contact")],size:10pt,space:2pt)}
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0{row(emails.join("；"),size:10pt,space:2pt)}
  }
  if has(s("introduction")){s("introduction")}
  if has(s("body")){s("body")}
  if has(s("appendix")){appendices(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10pt,space:2pt)}
  statement([作者贡献：],"author-contributions",size:10pt)
  statement([利益冲突：],"competing-interests",size:10pt)
  statement([伦理声明：],"ethics-statement",size:10pt)
  statement([AI使用声明：],"ai-disclosure",size:10pt)
  refs()
}
