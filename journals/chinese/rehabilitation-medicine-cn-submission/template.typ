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
    let labels=if en{("Objective","Methods","Results","Conclusion")}else{("目的","方法","结果","结论")}
    let keys=("objective","methods","results","conclusions")
    let parts=keys.zip(labels).map(((k,l))=>{
      let c=s("abstract-"+if en{"en-"+k}else{k})
      if has(c){[#text(font:if en{latin-serif}else{zh-strong},weight:"bold",l)#h(1em)#c]}
    }).filter(has)
    let raw=s(if en{"abstract-en"}else{"abstract"})
    if has(raw) or parts.len()>0{
      row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[【Abstract】]}else{[【摘要】]})#if has(raw){raw}#if parts.len()>0{if has(raw){parbreak()};parts.join(parbreak())}],font:if en{latin-serif}else{zh-serif},size:9pt,base:16pt,space:2pt)
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[【Key words】]}else{[【关键词】]})#kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif},size:9pt,base:16pt)}
  }
  let front-foot()={
    let fund=m(if meta.is_blind{"funding_blind"}else{"funding"})
    if has(fund){row([#strong[基金项目：]#fund],space:3pt)}
    if not meta.is_blind{
      if has(m("author_details")){row([#strong[作者学历及职称：]#m("author_details")])}
      if has(m("first_author_bio")){row([#strong[第一作者：]#m("first_author_bio")])}
      if has(m("corresponding_bio")) or cor.len()>0{
        row([#strong[通信作者：]#if cor.len()>0{cor.map(a=>[#a.name#if has(a.at("email",default:"")){[，E-mail：#a.email]}]).join("；")}#if has(m("corresponding_bio")){[#h(.5em)#m("corresponding_bio")]}])
      }
    }
  }
  let statement(tag,k,size:8pt)={
    let v=s(if meta.is_blind{k+"-blind"}else{k})
    if has(v){row([#text(font:zh-strong,weight:"bold",tag)#h(1em)#v],size:size,base:14pt,space:2pt)}
  }
  set heading(numbering:"1.1.1.1")
  show heading:set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9pt,below:5pt,sticky:true)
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
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let tr=(:)
    for ln in m("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang=="zh" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,leading:5.25pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)}
  }
  titles();front-foot();abs();titles(en:true);abs(en:true)
  if has(s("introduction")){s("introduction")}
  if has(s("body")){s("body")}
  statement([伦理审批及知情同意：],"ethics-statement")
  if has(s("appendix")){appendices(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢]#h(1em)#s("acknowledgements")],size:10pt,space:2pt)}
  statement([作者贡献声明],"author-contributions")
  statement([利益冲突],"competing-interests")
  refs()
}
