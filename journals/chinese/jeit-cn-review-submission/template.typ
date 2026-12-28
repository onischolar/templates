
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let blind=meta.is_blind
  let aa=if blind{()}else{meta.authors}
  let membership(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let uu=aa.map(membership).flatten().dedup()
  let english-unit(u)=aa.map(a=>a.at("affiliation_list",default:())).flatten().filter(v=>v.at("name",default:"")==u).map(v=>v.at("name_en",default:"")).find(v=>v!="")
  let en-names=meta.at("authors_en",default:"").split("\n")
  let en-units=meta.at("affiliations_en",default:"").split("\n")
  let cn=latin-serif+zh-serif
  let heading-face=zh-strong
  let mid(x,n:10.5pt,w:"regular",sticky:false)=block(width:100%,sticky:sticky,{
    set par(first-line-indent:0pt,justify:false,leading:n*.5,spacing:n*.5)
    align(center,text(x,font:cn,size:n,weight:w,top-edge:1em,bottom-edge:0pt))
  })
  let names(en:false)=aa.enumerate().map(((i,a))=>{
    let explicit=en-names.at(i,default:"");let name=if en{if explicit!=""{explicit}else{a.at("name_en",default:"")}}else{a.name}
    let n=if uu.len()>1{membership(a).map(v=>str(uu.position(x=>x==v)+1)).join(",")}else{""}
    let mark=n+(if a.at("corresponding",default:false){"*"}else{""})
    if name==""{[]}else{[#name#if mark!=""{super(mark)}]}
  }).filter(x=>x!=[]).join([, ])
  let units(en:false)={for (i,u) in uu.enumerate(){
    let e=en-units.at(i,default:"");let alt=english-unit(u);let s=if en{if e!=""{e}else if alt!=none{alt}else{""}}else{u}
    if s!=""{mid([#if uu.len()>1{[#(i+1). ]}#s],sticky:en)}
  }}
  let abstract(c,keys,eng:false)={ 
    set par(justify:true,first-line-indent:0pt)
    if c!=none{block([#strong(if eng{[Abstract:]}else{[摘要：]})#if eng{h(.4em)}#c])}
    if keys.len()>0{block([#strong(if eng{[Keywords:]}else{[关键词：]})#if eng{h(.4em)}#keys.join(if eng{"; "}else{"；"})])}
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:none,footer:none)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.25pt,spacing:5.25pt,first-line-indent:(amount:21pt,all:true),justify:true)
  mid(meta.title,n:18pt,w:"bold")
  if aa.len()>0{v(5pt);mid(names());units()}
  if not blind{
    let fund=meta.at("funding",default:"")
    let fund-en=meta.at("funding_en",default:"")
    let corr=meta.at("corresponding_contact",default:"")
    if fund!="" or fund-en!="" or corr!=""{place(bottom,float:true,clearance:7pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      set text(size:9pt)
      line(length:35mm,stroke:.5pt);v(3pt)
      if fund!=""{block([基金项目：#fund])}
      if fund-en!=""{block([Foundation Item: #fund-en])}
      if corr!=""{block([通信作者：#corr])}
    }))}
  }
  v(5pt)
  abstract(slots.at("abstract",default:none),meta.keywords_list)
  if meta.at("clc",default:"")!=""{block({set par(first-line-indent:0pt); [*中图分类号：* #meta.clc]})}
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:heading-face,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:heading-face,size:11pt,weight:"bold")
  show heading.where(level:3):set text(font:heading-face,size:10.5pt,weight:"bold")
  show heading.where(level:4):set heading(numbering:(..n)=>numbering("(1)",n.pos().at(-1,default:1)))
  show heading:set block(above:7pt,below:4pt,sticky:true)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(stroke:none,inset:(x:4pt,y:3pt),align:center+horizon)
  show table:it=>{
    let head=it.children.at(0,default:none)
    if head!=none and head.func()==table.header and not it.children.any(v=>v.func()==table.hline or v.func()==table.footer){
      table(columns:it.columns,align:center+horizon,table.header(table.hline(stroke:1pt),..head.children,table.hline(stroke:.5pt)),
        ..it.children.slice(1),table.footer(table.hline(stroke:1pt)))
    }else{it}
  }
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(13).map(q=>q.join("")).join(sym.zws)
  slots.body
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
  let bibliography=slots.at("bib_entries",default:())
  if bibliography.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
    heading([参考文献],numbering:none)
    let pairs=meta.at("reference_translation",default:"").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2)
    set text(size:9pt)
    {set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt);slots.at("bib_manual", default: none)}
    oni-bib-default(entries:bibliography.map(e=>{
      let x=pairs.find(q=>q.first()==e.key)
      if e.lang=="zh" and x!=none and x.last()!=""{e.insert("body",[#e.body#linebreak()#text(x.last(),font:latin-serif)])}
      e
    }),leading:2.5pt,entry-spacing:2.5pt)
  }
  if not blind{
    let bio=meta.at("author_biography",default:"")
    if bio!="" or "biography" in slots{
      heading([作者简介],numbering:none)
      if bio!=""{block(bio)}
      if "biography" in slots{slots.biography}
    }
  }
  let en=meta.at("title_en",default:"")
  let parts=(("Objective","abstract_objective"),("Methods","abstract_methods"),
    ("Results and Discussions","abstract_results"),("Conclusions","abstract_conclusions"))
  if en!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0 or parts.any(x=>meta.at(x.last(),default:"")!=""){
    v(10pt)
    if en!=""{mid(en,n:14pt,w:"bold",sticky:true)}
    if names(en:true)!=[]{mid(names(en:true),sticky:true);units(en:true)}
    if "abstract-en" in slots{abstract(slots.at("abstract-en"),meta.keywords_en_list,eng:true)}
    else{
      set par(first-line-indent:0pt)
      for (label,key) in parts{
        let t=meta.at(key,default:"")
        if t!=""{block([#strong(label+"：") #t])}
      }
      abstract(none,meta.keywords_en_list,eng:true)
    }
  }
  if "appendix" in slots{render-appendix(slots.appendix)}
}
