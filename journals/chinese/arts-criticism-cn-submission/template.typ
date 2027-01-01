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
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  set footnote(numbering:"[1]")
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:4.5pt,spacing:4.5pt)
  show footnote.entry:it=>if it.note.numbering=="[1]"{[]}else{it}
  let box(tag,value,font:zh-kai,size:10.5pt)=if has(value){
    block(width:100%,{
      set text(font:font,size:size,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:2em,all:true),leading:7.6pt,spacing:7.6pt,justify:true)
      [#text(font:if font==latin-serif{latin-serif}else{zh-strong},weight:"bold",tag)#value]
    })
  }
  let titles(en:false)={
    if en{
      if has(m("title_en")){row(align(center,text(font:latin-serif,size:14pt,weight:"bold",m("title_en"))),size:14pt)}
      if people.len()>0{
        row(align(center,text(font:latin-serif,size:10.5pt,weight:"bold",byline(en:true))),font:latin-serif,size:10.5pt)
        row(align(center,unitline(en:true)),font:latin-serif,size:10.5pt)
      }
    }else{
      row(align(center,[#text(font:zh-serif,size:16pt,weight:"bold",meta.title)#if has(m("subtitle")){linebreak();text(font:zh-serif,size:14pt,m("subtitle"))}]),size:16pt,base:22pt)
      if people.len()>0{row(align(center,text(font:zh-kai,size:10.5pt,byline())),font:zh-kai,size:10.5pt);row(align(center,unitline()),font:zh-kai,size:10.5pt)}
    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    let font=if en{latin-serif}else{zh-kai}
    box(if en{[〖Abstract〗]}else{[内容提要：]},content,font:font)
    if kw.len()>0{box(if en{[〖Keywords〗]}else{[关键词：]},kw.join(if en{", "}else{"；"}),font:font)}
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:(..args)=>{
    let ns=args.pos();let n=ns.last()
    if ns.len()==1{numbering("一、",n)}
    else if ns.len()==2{numbering("（一）",n)}
    else if ns.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  })
  show heading:set text(font:zh-kai,size:10.5pt)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-serif,size:12pt)
  show heading.where(level:2).or(heading.where(level:3)):set par(first-line-indent:(amount:2em,all:true),justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  let figure-layout(parts)={
    let captions={parts.words;parts.captions}
    let note=if parts.note!=none{block(above:.35em,align(left,text(font:zh-serif,size:9pt,parts.note)))}
    if parts.above{captions;parts.body;note}else{parts.body;captions;note}
    parts.footnotes
  }
  show:oni-figures.with(layout:figure-layout,translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:.5pt,align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.5pt,spacing:0pt)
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
  let note-counter=counter("article-endnote")
  let body-flow(doc)={
    show footnote:n=>context{
      note-counter.step()
      context{
        let i=note-counter.get().first()
        [#metadata((index:i,body:n.body))<article-endnote-record>#link(label("article-endnote-"+str(i)),super(numbering("[1]",i)))]
      }
    }
    doc
  }
  let endnotes()=context{
    let notes=query(<article-endnote-record>).map(x=>x.value)
    let manual=s("notes")
    if notes.len()>0 or has(manual){
      heading(numbering:none)[注释]
      set text(size:12pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:4pt)
      for n in notes{
        block(width:100%,[#metadata(none)#label("article-endnote-"+str(n.index)) #numbering("[1]",n.index) #n.body])
      }
      if has(manual){manual}
    }
  }
  let refs()={
    let manual=s("bib_manual")
    let alternate=m("style",d:none) not in (none,"","https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/chinese/arts-criticism-cn-submission/references.csl" )
    if alternate and (has(s("bibliography")) or slots.bib_entries.len()>0){
      heading(numbering:none)[参考文献]
      render-bib(s("bibliography"),size:12pt,leading:6pt,hanging-indent:2em)
    }else if has(manual){heading(numbering:none)[参考文献];manual}
  }
  titles()
  titles(en:true)
  abs()
  if not meta.is_blind{
    let bios=m("author_details")
    let details=people.map(a=>[#a.name、#a.affiliation_list.map(u=>u.name).join("、")]).join("；")
    if has(bios){box([作者简介：],bios)}
    else if people.len()>0{box([作者简介：],details)}
  }
  let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
  box([基金项目：],fund)
  if has(s("introduction")){body-flow(s("introduction"))}
  if has(s("body")){body-flow(s("body"))}
  if has(s("appendix")){body-flow(appendices(s("appendix")))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:11pt,base:17pt,space:2pt)}
  statement([作者贡献：],"author-contributions",size:12pt)
  statement([利益冲突：],"competing-interests",size:12pt)
  statement([伦理声明：],"ethics-statement",size:12pt)
  statement([AI使用声明：],"ai-disclosure",size:12pt)
  endnotes()
  refs()
  if has(s("abstract-en")) or meta.keywords_en_list.len()>0 {abs(en:true)}
  if not meta.is_blind{
    if has(m("contact")){row([联系方式：#m("contact")],size:10.5pt)}
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email]).join("；")
    if has(emails){row(emails,size:10.5pt)}
  }
}
