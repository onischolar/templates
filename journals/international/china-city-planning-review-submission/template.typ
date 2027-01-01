#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let zh=m("article_language",d:"en")=="zh"
  let lab(en,cn)=if zh{cn}else{en}
  let ff=if zh{zh-serif}else{latin-serif}
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:ff,size:12pt,lang:if zh{"zh"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:zh,first-line-indent:if zh{(amount:2em,all:true)}else{0pt})
  show:oni-figures
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:ff,weight:"bold",size:12pt)
  set heading(numbering:none)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:lab([Figure],[图]))
  show figure.where(kind:table):set figure(supplement:lab([Table],[表]))
  set figure(numbering:"1",gap:5pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:5pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  block(width:100%,above:6pt,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
  if authors.len()>0{
    align(center,authors.map(a=>{
      let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
      [#a.name#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false){super(sym.ast)}]
    }).join(if zh{ "，" }else{", "}))
    for (i,u) in units.enumerate(){align(center,[#if units.len()>1{[#(i+1). ]}#u.name])}
    for a in authors.filter(a=>has(a.at("email",default:""))){align(center,[#a.name: #a.email])}
  }
  if has(m("book_review_details")){block(m("book_review_details"))}
  sec("abstract",lab([Abstract],[摘要]))
  if meta.keywords_list.len()>0{block([#strong(lab([Keywords: ],[关键词：]))#meta.keywords_list.join(if zh{"；"}else{"; "})])}
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if not meta.is_blind{sec("acknowledgements",lab([Acknowledgements],[致谢]))}
  for (k,l) in (("author-contributions",lab([Author contributions],[作者贡献])),("competing-interests",lab([Competing interests],[利益冲突])),("funding",lab([Funding],[基金项目])),("ai-disclosure",lab([AI disclosure],[AI使用声明]))){sec(if meta.is_blind{k+"-blind"}else{k},l)}
  if has(s("bibliography")){heading(numbering:none,lab([References],[参考文献]));render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:4pt,hanging-indent:1.5em)}
  if has(s("appendix")){
    let doc=s("appendix")
    let ns=doc.fields().at("children",default:(doc,))
    let cuts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    let section(c,l)={
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      let num(n)=l+str(n)
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")")
      c
    }
    counter(heading).update(0)
    set heading(supplement:[],numbering:(..n)=>if n.pos().len()==1{lab("Appendix ","附录 ")+numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())})
    if cuts.len()==0{heading(lab([Appendix],[附录]));section(doc,"A")}
    else{for (i,start) in cuts.enumerate(){let stop=cuts.at(i+1,default:ns.len());ns.at(start);section(((if i==0{ns.slice(0,start)}else{()})+ns.slice(start+1,stop)).join(),numbering("A",i+1))}}
  }
  sec("supplement",lab([Supplementary material],[补充材料]))
}
