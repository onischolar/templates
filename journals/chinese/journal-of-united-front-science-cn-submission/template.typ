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
    if has(n){[#if units.len()>1{[#(i+1). ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.6pt,spacing:6pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:18.1pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:7.6pt,spacing:4.5pt)
  show footnote.entry: it=>if it.note.numbering=="①"{[]}else{it}
  let author-notes()={
    let fund=if meta.is_blind{""}else{m("funding")}
    let bio=if meta.is_blind{""}else{m("author_details")}
    if has(fund) or has(bio){
      footnote(numbering:_=>[],{
        if has(bio){[#strong[作者简介：]#bio]}
        if has(bio) and has(fund){parbreak()}
        if has(fund){[#strong[基金项目：]#fund]}
      })
      counter(footnote).update(0)
    }
  }
  let titles(en:false)={
    if en{
      if has(m("title_en")){block(width:100%,above:8pt,below:4pt,align(center,text(font:zh-serif,size:10.5pt,weight:"bold",m("title_en"))))}
      if people.len()>0{
        row(byline(en:true),font:zh-serif,size:10.5pt,base:18.1pt)
        row(unitline(en:true),font:zh-serif,size:10.5pt,base:18.1pt)
      }
    }else{
      block(width:100%,sticky:true,align(center,[
        #text(font:zh-serif,size:10.5pt,weight:"bold",meta.title)#author-notes()
        #if has(m("subtitle")){linebreak();text(font:zh-serif,size:10.5pt,m("subtitle"))}
      ]))
      if people.len()>0{
        row(align(center,byline()),size:10.5pt,base:18.1pt)
        row(align(center,[(#unitline())]),size:10.5pt,base:18.1pt)
      }
    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if has(content){row([#strong(if en{[Abstract: ]}else{[摘要：]})#content],font:zh-serif,size:10.5pt,base:18.1pt,space:2pt)}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:zh-serif,size:10.5pt,base:18.1pt,space:2pt)}
    if not en and has(m("classification")){row([#strong[中图分类号：]#m("classification")],size:10.5pt,base:18.1pt,space:2pt)}
  }
  let statement(tag,k,size:10.5pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-serif,weight:"bold",tag)#h(1em)#v],size:size,base:18.1pt,space:2pt)}
  }
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一、",n)}
    else if ns.len()==2{numbering("（一）",n)}
    else if ns.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:7.6pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.6pt,spacing:0pt)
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
        [#metadata((index:i,body:n.body))<article-endnote-record>#link(label("article-endnote-"+str(i)),super(numbering("①",i)))]
      }
    }
    doc
  }
  let endnotes()=context{
    let notes=query(<article-endnote-record>).map(x=>x.value)
    let manual=s("notes")
    if notes.len()>0 or has(manual){
      heading(numbering:none)[注释]
      set text(size:10.5pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:7.6pt,spacing:4pt)
      for n in notes{
        block(width:100%,[#metadata(none)#label("article-endnote-"+str(n.index)) #numbering("①",n.index) #n.body])
      }
      if has(manual){manual}
    }
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:7.6pt,hanging-indent:2em)
  }
  if m("document_part",d:"complete")=="ai-declaration"{
    heading(numbering:none)[人工智能工具使用说明]
    let ai=s(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"})
    if has(ai){ai}
    return
  }
  titles()
  abs()
  if has(s("introduction")){body-flow(s("introduction"))}
  if has(s("body")){body-flow(s("body"))}
  if has(s("appendix")){body-flow(appendices(s("appendix")))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt,base:18.1pt,space:2pt)}
  statement([作者贡献：],"author-contributions",size:10.5pt)
  statement([利益冲突：],"competing-interests",size:10.5pt)
  statement([伦理声明：],"ethics-statement",size:10.5pt)
  statement([AI使用声明：],"ai-disclosure",size:10.5pt)
  endnotes()
  refs()
  titles(en:true)
  abs(en:true)
  if not meta.is_blind{
    let contact=m("contact")
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email]).join("；")
    if has(contact){row([#strong[联系方式：]#contact],size:10.5pt,base:18.1pt,space:2pt)}
    if has(emails){row(emails,size:10.5pt,base:18.1pt,space:2pt)}
  }
}
