#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:24pt))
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
  set page(paper:"a4",margin:(x:(210mm - 37*12pt)/2,y:(297mm - (30*20.7pt+12pt))/2),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  set footnote(numbering:page-footnotes("①"))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:2em,leading:1.35pt,spacing:1.35pt,justify:true)
  let author-notes()={
    let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
    let ack=if meta.is_blind{none}else{s("acknowledgements")}
    if has(fund) or has(ack){
      footnote(numbering:_=>"*",{
        if has(fund){fund}
        if has(fund) and has(ack){parbreak()}
        if has(ack){ack}
      })
    }
  }
  let titles(en:false)={
    if en{
      if has(m("title_en")){block(width:100%,above:8pt,below:4pt,align(center,text(font:latin-serif,size:14pt,weight:"bold",m("title_en"))))}
      if people.len()>0{
        block(width:100%,align(center,text(font:latin-serif,size:14pt,style:"italic",people.map(a=>a.at("name_en",default:"")).filter(has).join(", "))))
      }
    }else{
      if has(m("section_name")){row(m("section_name"),font:zh-strong,size:12pt,bold:true,base:20.7pt)}
      block(width:100%,sticky:true,align(center,[
        #text(font:zh-kai,size:18pt,weight:"bold",meta.title)#author-notes()
        #if has(m("subtitle")){linebreak();text(font:zh-fangsong,size:15pt,m("subtitle"))}
      ]))
      if people.len()>0{
        block(width:100%,above:5pt,below:4pt,align(center,text(font:zh-kai,size:14pt,people.map(a=>a.name).filter(has).join("　"))))
      }
    }
  }
  let abs(en:false)={
    let content=s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    let bio=if not en and not meta.is_blind{m("author_details")}else{""}
    let contact=if not en and not meta.is_blind{m("contact")}else{""}
    let affiliations=if not en{unitline()}else{unitline(en:true)}
    let emails=if not en{people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email]).join("；")}else{[]}
    if has(content) or kw.len()>0 or has(bio) or has(contact) or has(affiliations) or has(emails){
      block(width:100%,inset:(x:if en{0pt}else{24pt}),above:3pt,below:4pt,{
        set text(font:if en{latin-serif}else{zh-kai},size:12pt,top-edge:1em,bottom-edge:0pt)
        set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
        if has(content){[#strong(if en{[Abstract：]}else{[【摘 要】]})#content];parbreak()}
        if kw.len()>0{[#strong(if en{[Keywords：]}else{[【关 键 词】]})#kw.join(if en{"; "}else{"　"})];parbreak()}
        if has(bio){[#strong[【作者简介】]#bio];parbreak()}
        if has(affiliations){affiliations;parbreak()}
        if has(contact){contact;parbreak()}
        if has(emails){block(width:100%,{set par(justify:false,first-line-indent:0pt);emails})}
      })
    }
    if not en{
      let c=m("classification")
      let d=m("document_code")
      if has(c) or has(d){row([#if has(c){[【中图分类号】#c]};#if has(d){[　【文献标识码】#d]}],size:12pt,base:20.7pt)}
    }
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一、",n)}
    else if ns.len()==2{numbering("（一）",n)}
    else if ns.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:(amount:2em,all:true),justify:false)
  show heading.where(level:1):set text(font:zh-kai,size:14pt,weight:"bold")
  show heading.where(level:1):set block(above:10.35pt,below:10.35pt,sticky:true)
  show heading.where(level:2):set text(font:zh-strong,size:12pt)
  show heading.where(level:2).or(heading.where(level:3)):set block(above:6pt,below:6pt,sticky:true)
  show quote.where(block:true):set text(font:zh-fangsong,size:12pt,top-edge:1em,bottom-edge:0pt)
  show quote.where(block:true):set par(leading:8.7pt,spacing:8.7pt)
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:7.5pt,top-edge:1em,bottom-edge:0pt)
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
  let refs()={
    let manual=s("bib_manual")
    let alternate=m("style",d:none) not in (none,"","https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/chinese/journal-of-university-of-chinese-academy-of-social-sciences-cn-submission/references.csl")
    if alternate and (has(s("bibliography")) or slots.bib_entries.len()>0){
      heading(numbering:none)[参考文献]
      render-bib(s("bibliography"),size:10.5pt,leading:6pt,hanging-indent:2em)
    }else if has(manual){heading(numbering:none)[参考文献];manual}
  }
  titles()
  abs()
  if has(s("introduction")){s("introduction")}
  if has(s("body")){s("body")}
  if has(s("appendix")){appendices(s("appendix"))}
  statement([作者贡献：],"author-contributions",size:12pt)
  statement([利益冲突：],"competing-interests",size:12pt)
  statement([伦理声明：],"ethics-statement",size:12pt)
  statement([AI使用声明：],"ai-disclosure",size:12pt)
  refs()
  titles(en:true)
  abs(en:true)
}
