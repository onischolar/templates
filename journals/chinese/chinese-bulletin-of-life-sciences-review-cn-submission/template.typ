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
    if has(n){[#if units.len()>1{[#(i+1). ]}#n]}
  }).filter(has).join(if en{"; "}else{"；"})
  let cor=people.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let row(c,font:zh-serif,size:12pt,bold:false,base:20.7pt,space:0pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(0pt,base - size),spacing:0pt,justify:false)
      c
    })
  }
  let front-note()={
    let notes=()
    if not meta.is_blind{
      for a in cor{notes.push([通信作者：#a.name#if has(a.at("email",default:"")){[ E-mail: #a.email]}])}
      if has(m("contact_phone")){notes.push([电话：#m("contact_phone")])}
    }
    let f=m(if meta.is_blind{"funding_blind"}else{"funding"})
    if has(f){notes.push([基金项目：#f])}
    if notes.len()>0{footnote(numbering:_=>[],notes.join(parbreak()))}
  }
  let titles(en:false)={
    if en{
      row(m("title_en"),font:latin-serif,size:12pt,base:20.7pt,bold:true,sticky:true,space:4pt)
      row(byline(en:true),font:latin-serif,size:12pt,base:20.7pt)
      if people.len()>0 and has(unitline(en:true)){row(unitline(en:true),font:latin-serif,size:12pt,base:20.7pt)}
    }else{
      row([#meta.title#front-note()],font:zh-strong,size:12pt,base:20.7pt,bold:true,sticky:true,space:4pt)
      row(byline(),size:12pt,base:20.7pt)
      if people.len()>0 and has(unitline()){row(unitline(),size:12pt,base:20.7pt)}
    }
  }
  let abs(en:false)={
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw){row([#strong(if en{[Abstract: ]}else{[摘　要：]})#raw],font:if en{latin-serif}else{zh-serif},space:2pt)}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[Key words: ]}else{[关键词：]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif})}
  }
  let statement(tag,k,size:12pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:20.7pt,space:2pt)}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show:oni-figures.with(translated:(image:[Figure],table:[Table]),layout:p=>{
    if p.kind==image{
      p.body
      if p.note!=none{block(width:100%,above:3pt,align(center,text(font:zh-serif,size:12pt,p.note)))}
      p.captions
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:12pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},align:center+horizon,inset:(x:3pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:2pt)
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
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献 (References)]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:12pt,leading:8.7pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:12pt,leading:8.7pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:12pt,leading:8.7pt,hanging-indent:2em)}
  }
  let ai=s(if meta.is_blind{"ai-attachment-blind"}else{"ai-attachment"})
  let part=m("submission_part",d:"manuscript")
  if part=="graphical-abstract"{s("graphical-abstract")}else if part=="ai-attachment"{ai}else{
  titles();abs();titles(en:true);abs(en:true)
  if has(s("graphical-abstract")){heading(numbering:none)[图文摘要];{set figure(numbering:none);s("graphical-abstract")}}
  if has(s("introduction")){heading(numbering:none)[前言];s("introduction");counter(heading).update(0)}
  if has(s("body")){s("body")}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("appendix")){appendices(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢]#h(1em)#s("acknowledgements")],size:12pt,space:2pt)}
  statement([作者贡献：],"author-contributions",size:12pt)
  statement([利益冲突：],"competing-interests",size:12pt)
  statement([AI使用声明：],"ai-disclosure",size:12pt)
  refs()
  if has(s("supplement")){heading(numbering:none)[补充材料];s("supplement")}
  if part=="complete" and has(ai){heading(numbering:none)[AI使用附件];ai}
  }
}
