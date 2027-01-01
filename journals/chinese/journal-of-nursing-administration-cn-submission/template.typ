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
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false){super(sym.ast)}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=units.enumerate().map(((i,u))=>{
    let n=u.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#if units.len()>1{[(#(i+1)) ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cor=people.filter(a=>a.at("corresponding",default:false))
  if cor.len()==0{
    let candidate=people.find(a=>has(a.at("email",default:"")))
    if candidate!=none{cor=(candidate,)}
  }
  let email=cor.map(a=>a.at("email",default:"")).filter(has)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:56.7pt,bottom:56.7pt,left:62.35pt,right:62.35pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:3pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:true)
      c
    })
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:9pt,base:14.5pt,sticky:true)
      row(byline(en:true),font:latin-serif,size:9pt,base:14.5pt)
      row(unitline(en:true),font:latin-serif,size:9pt,base:14.5pt)
    }else{
      row(meta.title,font:zh-strong,size:18pt,base:24pt,bold:true,sticky:true)
      row(byline(),font:zh-kai,size:10.5pt,base:17pt)
      row(unitline(),font:zh-kai,size:10.5pt,base:17pt)
    }
  }
  let abs(en:false)={
    let labels=if en{("Objective","Method(s)","Result(s)","Conclusion")}else{("目的","方法","结果","结论")}
    let keys=("objective","methods","results","conclusions")
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#text(font:if en{latin-serif}else{zh-strong},weight:"bold",l)#h(1em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw) or parts.len()>0{
      row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[【Abstract】]}else{[【摘要】]})#if has(raw){raw}#if parts.len()>0{if has(raw){parbreak()};parts.join([#h(.5em)])}],font:if en{latin-serif}else{zh-serif},size:9pt,base:16pt,space:2pt)
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[【Key words】]}else{[【关键词】]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:9pt,base:16pt)}
  }
  let front-foot()={
    let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
    let first=if meta.is_blind{""}else{m("first_author_bio")}
    let contact=if meta.is_blind{""}else{m("corresponding_bio")}
    if has(fund) or has(first) or has(contact) or cor.len()>0{
      footnote(numbering:_=>[],{
        if has(fund){[#strong[基金项目：]#fund];parbreak()}
        if has(first){[#strong[作者简介：]#if people.len()>0{[#people.first().name，]}#first];parbreak()}
        if not meta.is_blind and (has(contact) or cor.len()>0){
          [#strong[通信作者：]#if cor.len()>0{cor.map(a=>[#a.name#if has(a.at("email",default:"")){[，E-mail：#a.email]}]).join("；")}#if has(contact){[#h(.5em)#contact]}]
        }
      })
      counter(footnote).update(0)
    }
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:"1.1.1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set block(above:2.8mm,below:2.8mm,sticky:true)
  let inline-headings(c)={
    let run(it,font,bold)={
      if it.numbering==none{it.body}else{
        [#text(font:font,size:10.5pt,weight:if bold{"bold"}else{"regular"})[#counter(heading).display(it.numbering) #it.body]#h(1em)]
      }
    }
    show heading.where(level:2):it=>run(it,zh-strong,true)
    show heading.where(level:3):it=>run(it,zh-kai,false)
    show heading.where(level:4):it=>run(it,zh-serif,false)
    oni-run-in-headings(c,levels:(2,3,4))
  }
  show:oni-figures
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
    row([【参考文献】],size:8pt,base:13.6pt,bold:false,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:5.6pt,hanging-indent:2em)
  }
  titles();front-foot();abs()
  if has(m("classification")) or has(m("document_code")) or has(m("article_doi")){
    row([#if has(m("classification")){[【中图分类号】#m("classification") ]}#if has(m("document_code")){[【文献标识码】#m("document_code") ]}#if has(m("article_doi")){[[DOI] #m("article_doi")]}],size:9pt,base:16pt)
  }
  titles(en:true);abs(en:true)
  if has(s("introduction")){s("introduction")}
  if has(s("body")){inline-headings(s("body"))}
  statement([伦理审批及知情同意：],"ethics-statement")
  if has(s("appendix")){appendices(s("appendix"))}
  statement([利益冲突],"competing-interests",size:9pt)
  if not meta.is_blind and has(s("acknowledgements")){row([#text(font:zh-strong,weight:"bold")[志谢]#h(1em)#s("acknowledgements")],size:8pt,base:14pt,space:2pt)}
  statement([作者贡献声明],"author-contributions")
  refs()
}
