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
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:15.6pt,spacing:15.6pt,justify:true)
  let row(c,font:zh-serif,size:12pt,bold:false,centered:false,space:5pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt,justify:not centered)
      align(if centered{center}else{left},c)
    })
  }
  let titles(en:false,author:true)={
    if en{
      row(m("title_en"),font:latin-serif,size:15pt,bold:true,centered:true,sticky:true)
      if author{row(byline(en:true),font:latin-serif,centered:true);row(unitline(en:true),font:latin-serif,size:11pt,centered:true)}
    }else{
      row(meta.title,font:zh-strong,size:18pt,bold:true,centered:true,sticky:true)
      if author{row(byline(),centered:true);row(unitline(),size:11pt,centered:true)}
    }
  }
  let abs(en:false)={
    let labels=if en{("Objective","Methods","Results","Conclusions")}else{("目的","方法","结果","结论")}
    let keys=("objective","methods","results","conclusions")
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#strong(l)#h(.5em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){row([#strong(if en{[Abstract: ]}else{[摘要：]})#raw],font:if en{latin-serif}else{zh-serif})}
    if parts.len()>0{
      if not has(raw){row([#strong(if en{[Abstract]}else{[摘要]})],font:if en{latin-serif}else{zh-serif},sticky:true)}
      for c in parts{row(c,font:if en{latin-serif}else{zh-serif},space:2pt)}
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Keywords: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif})}
  }
  let line(tag,k)=if has(m(k)){row([#strong(tag)#m(k)])}
  let fund()={
    let v=m(if meta.is_blind{"funding_blind"}else{"funding"})
    if has(v){footnote(numbering:_=>[],[#strong[基金项目：]#v]);counter(footnote).update(0)}
  }
  let info-page(include-fund:true)={
    titles()
    if not meta.is_blind{
      line([第一及通信作者信息：],"author_details")
      line([第一作者简介：],"degree_position")
      if cor.len()>0{row([通信作者：#cor.map(a=>a.name).join("；")#if email.len()>0{[，Email：#email.join("；")]}])}
      line([联系电话：],"telephone")
      line([通讯地址及邮编：],"address")
    }
    line([正文字数：],"word_count")
    if include-fund{fund()};titles(en:true)
  }
  let statement(tag,k)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#strong(tag)#v])}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:11pt)
  show heading.where(level:4):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:6pt,sticky:true)
  show:oni-figures
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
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
  let collect-art(content)={
    show figure.where(kind:image):f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<cjo-art>])
    }
    content
  }
  let end-art()=context{
    for x in query(<cjo-art>).map(m=>m.value){
      align(center,x.body)
      if has(x.title){row([#x.supplement #if x.n!=none{x.n} #x.title],size:10.5pt,centered:true)}
      if has(x.translated){row([Figure #if x.n!=none{x.n} #x.translated],font:latin-serif,size:10.5pt,centered:true)}
      if has(x.note){row(x.note,size:10.5pt)}
      x.footnotes
    }
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,hanging-indent:2em)
  }
  let part=m("document_part",d:"main")
  if part=="author-info"{info-page()}
  else{
    titles();fund();abs()
    titles(en:true);abs(en:true)
    collect-art({
      if has(s("body")){s("body")}
      if has(s("appendix")){appendices(s("appendix"))}
    })
    statement([伦理审批及知情同意：],"ethics-statement")
    statement([注册信息：],"trial-registration")
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
    statement([作者贡献声明：],"author-contributions")
    statement([利益冲突声明：],"competing-interests")
    refs();end-art()
    if part=="complete"{pagebreak(weak:true);info-page(include-fund:false)}
  }
}
