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
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:4.5pt,spacing:4.5pt)
  let part=m("document_part",d:"main")
  let author-notes()={
    let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
    let ack=if meta.is_blind{none}else{s("acknowledgements")}
    if has(fund) or has(ack){
      footnote({
        if has(fund){[#strong[基金项目：]#fund]}
        if has(fund) and has(ack){parbreak()}
        if has(ack){ack}
      })
    }
  }
  let titles(en:false,note:false,aff:false)={
    if en{
      if has(m("title_en")){block(width:100%,above:8pt,below:4pt,align(center,text(font:latin-serif,size:12pt,weight:"bold",m("title_en"))))}
      if people.len()>0{block(width:100%,align(center,text(font:latin-serif,size:10.5pt,byline(en:true))))}
      if aff{row(unitline(en:true),font:latin-serif,size:9pt,base:15.6pt)}
    }else{
      block(width:100%,sticky:true,align(center,[
        #text(font:zh-strong,size:22pt,meta.title)#if note{author-notes()}
        #if has(m("subtitle")){linebreak();text(font:zh-kai,size:14pt,weight:"bold",[——#m("subtitle")])}
      ]))
      if people.len()>0{block(width:100%,above:4pt,below:4pt,align(center,text(font:zh-kai,size:12pt,byline())))}
      if aff{row(unitline(),size:9pt,base:15.6pt)}
    }
  }
  let abs(en:false,long:false)={
    let content=s(if long{if en{"long-abstract-en"}else{"long-abstract"}}else{if en{"abstract-en"}else{"abstract"}})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Key words：]}else{[\[关键词\]]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:9pt,base:15.6pt,space:2pt)}
    if has(content){row([#strong(if long{if en{[Extended abstract：]}else{[长摘要：]}}else{if en{[Abstract：]}else{[\[摘  要\]]}})#content],font:if en{latin-serif}else{zh-serif},size:if long{10.5pt}else{9pt},base:15.6pt,space:2pt)}
    if not en and not long{
      let values=(("classification",[\[中图分类号\]]),("document_code",[\[文献标识码\]]),("article_number",[\[文章编号\]]))
      let v=values.filter(x=>has(m(x.first()))).map(x=>[#strong(x.last())#m(x.first())]).join(h(1em))
      if has(v){row(v,size:9pt,base:15.6pt)}
    }
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:(..args)=>if args.pos().len()==1{numbering("1.",args.pos().first())}else{numbering("1.1",..args.pos())})
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:12pt)
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:(amount:2em,all:true),justify:false)
  show heading:set block(above:8pt,below:4pt,sticky:true)
  show heading.where(level:1):set block(above:12pt,below:6pt,sticky:true)
  show quote.where(block:true):set text(font:zh-kai,size:10.5pt)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[：])
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:table):it=>{show figure.caption:set align(left);show figure.caption:cap=>pad(left:2em,cap);it}
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:6.6pt,spacing:0pt)
  show table.cell.where(y:0):set text(font:zh-strong)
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
    block(width:100%,align(center,text(font:zh-strong,size:9pt,[\[参考文献\]])))
    render-bib(s("bibliography"),size:9pt,leading:6.6pt,hanging-indent:18pt)
  }
  let contacts()=if not meta.is_blind{
    for (key,tag) in (("author_details",[作者简介：]),("contact",[联系方式：])){
      if has(m(key)){row([#strong(tag)#m(key)],size:10.5pt,base:15.6pt)}
    }
    let emails=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email]).join("；")
    if has(emails){row(emails,size:10.5pt,base:15.6pt)}
  }
  let long-abs()={
    if has(s("long-abstract")){titles(aff:true);abs(long:true)}
    if has(s("long-abstract-en")){titles(en:true,aff:true);abs(en:true,long:true)}
  }
  if part=="title-page"{
    titles(note:true,aff:true)
    abs()
    titles(en:true,aff:true)
    abs(en:true)
    contacts()
  }else if part=="long-abstracts"{
    long-abs()
  }else if part=="supplement"{
    if has(s("supplement")){s("supplement")}
  }else{
    titles(note:true)
    if part=="complete"{abs()}
    if has(s("introduction")){s("introduction")}
    if has(s("body")){s("body")}
    if has(s("appendix")){appendices(s("appendix"))}
    statement([作者贡献：],"author-contributions",size:10.5pt)
    statement([利益冲突：],"competing-interests",size:10.5pt)
    statement([伦理声明：],"ethics-statement",size:10.5pt)
    statement([AI使用声明：],"ai-disclosure",size:10.5pt)
    refs()
    if part=="complete"{
      titles(en:true,aff:true);abs(en:true);contacts()
      if has(s("long-abstract")) or has(s("long-abstract-en")){pagebreak(weak:true);long-abs()}
      if has(s("supplement")){pagebreak(weak:true);s("supplement")}
    }
  }
}
