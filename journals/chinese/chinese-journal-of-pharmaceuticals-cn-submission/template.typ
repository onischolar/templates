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
    if has(n){[#n#if units.len()>1 and ix.len()>0{super(ix.map(str).join(","))}#if a.at("corresponding",default:false) and a!=people.first(){super(sym.ast)}]}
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
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:4pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,bold:false,base:16pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:true)
      c
    })
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:14pt,base:19pt,bold:true,sticky:true,space:4pt)
      row(byline(en:true),font:latin-serif,size:11pt,base:16pt)
      row(unitline(en:true),font:latin-serif,size:10.5pt,base:15pt)
    }else{
      row(meta.title,font:zh-serif,size:16pt,base:23pt,bold:true,sticky:true)
      row(byline(),font:zh-serif,size:11pt,base:16pt)
      row(unitline(),font:zh-serif,size:10.5pt,base:16pt)
    }
  }
  let abs(en:false)={
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){row([#strong(if en{[Abstract: ]}else{[摘 要：]})#raw],font:if en{latin-serif}else{zh-serif},size:10.5pt,base:16pt,space:3pt)}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Key words: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:10.5pt,base:16pt)}
  }
  let front-foot()={
    let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
    let first=if meta.is_blind{""}else{m("first_author_bio")}
    let contact=if meta.is_blind{""}else{m("corresponding_bio")}
    let firstaddr=if meta.is_blind{""}else{m("first_author_contact")}
    let coraddr=if meta.is_blind{""}else{m("corresponding_contact")}
    if has(fund) or has(first) or has(contact) or has(firstaddr) or has(coraddr) or cor.len()>0{
      footnote(numbering:_=>[],{
        if has(fund){[#strong[基金项目：]#fund];parbreak()}
        if has(first){[#strong[作者简介：]#first];parbreak()}
        if has(firstaddr){[#strong[第一作者联系方式：]#firstaddr];parbreak()}
        if not meta.is_blind and (has(contact) or has(coraddr) or cor.len()>0){
          [#strong[通信作者：]#if cor.len()>0{cor.map(a=>[#a.name#if has(a.at("email",default:"")){[，E-mail：#a.email]}]).join("；")}#if has(contact){[#h(.5em)#contact]}#if has(coraddr){[#h(.5em)#coraddr]}]
        }
      })
      counter(footnote).update(0)
    }
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-serif,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:"1.1.1.1")
  show heading:set text(font:zh-serif,size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading:it=>if it.numbering==none{it}else{
    [#counter(heading).display(it.numbering)#h(3em)#it.body]
  }
  show:oni-figures.with(layout:p=>{
    let captions={
      if p.caption!=none{p.caption}
      if has(p.translated){
        let label=if p.kind==table{[Table]}else{[Fig.]}
        let number=if p.number==none{[]}else{p.number.fields().at("children",default:(p.number,)).last()}
        align(center,row([#label #number #p.translated],font:latin-serif,size:9pt,base:13pt))
      }
    }
    if p.above{captions;p.body}else{p.body;if has(p.note){row(p.note,size:9pt,space:2pt)};captions}
    if p.above and has(p.note){row(p.note,size:9pt,space:2pt)}
    p.footnotes
  })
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
    render-bib(s("bibliography"),size:10pt,leading:5pt,hanging-indent:2em)
  }
  let part=m("document_part",d:"main")
  if part=="attachments"{
    row([附件 1：增强出版附件],size:14pt,bold:true,base:19pt)
    if has(s("appendix")){appendices(s("appendix"))}
    refs()
  }else{
    titles();front-foot();abs();titles(en:true);abs(en:true)
    if has(s("introduction")){s("introduction")}
    if has(s("body")){s("body")}
    statement([伦理审批及知情同意：],"ethics-statement")
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢]#h(1em)#s("acknowledgements")],space:2pt)}
    statement([作者贡献声明],"author-contributions")
    statement([利益冲突],"competing-interests")
    refs()
    if has(s("graphical-abstract")){row([Graphical abstract],font:latin-serif,size:12pt,bold:true,sticky:true,space:7pt); {show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}
    if has(s("appendix")){
      if part=="complete"{appendices(s("appendix"))}
      else{row([增强出版附件另交（可导出“增强出版附件”文件）。],space:3pt)}
    }
  }
}
