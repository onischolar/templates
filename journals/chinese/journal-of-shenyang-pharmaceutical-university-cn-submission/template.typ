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
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false) and a==people.find(x=>x.at("corresponding",default:false)){super(sym.ast)}]}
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
  cor=if cor.len()>0{(cor.first(),)}else{cor}
  let email=cor.map(a=>a.at("email",default:"")).filter(has)
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",tracking:.3pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,centered:false,ital:false,space:4pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},style:if ital{"italic"}else{"normal"},tracking:0pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(1.5pt,15.6pt-size),spacing:0pt,justify:not centered)
      align(if centered{center}else{left},c)
    })
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:22pt,bold:true,centered:true,sticky:true)
      row(byline(en:true),font:latin-serif,size:12pt,centered:true)
      row(unitline(en:true),font:latin-serif,size:10.5pt,ital:true,centered:true)
    }else{
      row(meta.title,font:zh-strong,size:22pt,bold:true,centered:true,sticky:true)
      row(byline(),font:zh-fangsong,size:12pt,centered:true)
      row(unitline(),size:9pt,centered:true)
    }
  }
  let abs(en:false)={
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){row([#strong(if en{[Abstract: ]}else{[摘要：]})#raw],font:if en{latin-serif}else{zh-serif},size:9pt,space:2pt)}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Key words: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:9pt,space:2pt)}
  }
  let statement(tag,k)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#strong(tag)#v])}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:10.5pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:4):set text(font:zh-kai,size:10pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:4pt,sticky:true)
  show:oni-figures.with(layout:p=>{
    let captions={
      if has(p.translated){
        let label=if p.kind==table{[Table]}else{[Fig.]}
        let number=if p.number==none{[]}else{p.number.fields().at("children",default:()).last()}
        row([#label #number #p.translated],font:latin-serif,size:9pt,bold:true,centered:true,space:1.5pt)
      }
      if p.caption!=none{p.caption}
    }
    if p.above{captions;p.body}else{p.body;if has(p.note){row(p.note,size:9pt,space:2pt)};captions}
    if p.above and has(p.note){row(p.note,size:9pt,space:2pt)}
    p.footnotes
  })
  set figure(numbering:"1",gap:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:1pt)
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
    row([参考文献：],font:zh-strong,size:10.5pt,bold:true,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:6.6pt,hanging-indent:2em)
  }
  row(m("article_number"),font:latin-serif,size:9pt)
  titles();abs()
  if has(m("classification")) or has(m("document_code")){
    row([#if has(m("classification")){[#strong[中图分类号：]#m("classification")]}#if has(m("document_code")){[#h(3em)#strong[文献标志码：]#m("document_code")]}],size:9pt)
  }
  titles(en:true);abs(en:true)
  let infos=(
    ([收稿日期：],m("received_date")),
    ([基金项目：],m(if meta.is_blind{"funding_blind"}else{"funding"})),
    ([作者简介：],if meta.is_blind{""}else{m("author_bio")}),
    ([#sym.ast 通信作者：],if meta.is_blind{""}else{if has(m("corresponding_bio")){m("corresponding_bio")}else if cor.len()>0{[#cor.first().name#if email.len()>0{[，E-mail #email.join("; ")]}]}else{""}}),
  ).filter(x=>has(x.at(1)))
  if infos.len()>0{row(infos.map(x=>[#strong(x.at(0))#x.at(1)]).join(linebreak()),size:9pt)}
  if has(s("introduction")){s("introduction")}
  if has(s("body")){s("body")}
  statement([伦理审批及知情同意：],"ethics-statement")
  if has(s("appendix")){appendices(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  statement([作者贡献声明：],"author-contributions")
  statement([利益冲突声明：],"competing-interests")
  refs()
}
